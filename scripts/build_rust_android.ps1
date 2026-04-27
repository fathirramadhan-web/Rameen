param(
    [string]$NdkPath = "H:\Android\Sdk\ndk\26.3.11579264"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$RustDir = Join-Path $RepoRoot "rust"
$JniDir = Join-Path $RepoRoot "android\app\src\main\jniLibs"
$ToolchainBin = Join-Path $NdkPath "toolchains\llvm\prebuilt\windows-x86_64\bin"
$ClangExe = Join-Path $ToolchainBin "clang.exe"

if (!(Test-Path $ClangExe)) {
    throw "Android NDK clang.exe not found at $ClangExe"
}

$targets = @(
    @{ Triple = "aarch64-linux-android"; Abi = "arm64-v8a"; ClangTarget = "aarch64-linux-android21" },
    @{ Triple = "x86_64-linux-android";  Abi = "x86_64";    ClangTarget = "x86_64-linux-android21" }
)

Push-Location $RustDir
try {
    foreach ($t in $targets) {
        Write-Host "Building rameen_core for $($t.Triple) ($($t.Abi))..."
        $upper = $t.Triple.ToUpper().Replace("-", "_")
        Set-Item -Path "Env:CARGO_TARGET_${upper}_LINKER" -Value $ClangExe
        Set-Item -Path "Env:CARGO_TARGET_${upper}_RUSTFLAGS" -Value "-C link-arg=--target=$($t.ClangTarget)"
        cargo build --release --target $t.Triple
        if ($LASTEXITCODE -ne 0) { throw "Cargo build failed for $($t.Triple)" }

        $outDir = Join-Path $JniDir $t.Abi
        New-Item -ItemType Directory -Force -Path $outDir | Out-Null
        Copy-Item -Force (Join-Path $RustDir "target\$($t.Triple)\release\librameen_core.so") (Join-Path $outDir "librameen_core.so")
        Write-Host "Copied -> $outDir\librameen_core.so"
    }
} finally {
    Pop-Location
}
Write-Host "Rust native libraries ready!"
