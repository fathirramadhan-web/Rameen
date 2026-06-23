import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';
import '../widgets/rameen_brand.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String _selectedGoal = 'Pass the JLPT';

  void _openAuthSheet(String goal) {
    setState(() => _selectedGoal = goal);
    final state = AppStateScope.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          14,
          24,
          MediaQuery.of(ctx).padding.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: RameenColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              state.t('Create your free account', 'Buat akun gratis Anda'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              state.t(
                'Next, start climbing from your JLPT level. You can change it anytime.',
                'Selanjutnya, mulai belajar dari level JLPT Anda. Bisa diubah kapan saja.',
              ),
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.65),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                state.completeOnboarding(
                  goal: _selectedGoal,
                  userEmail: 'learner@rameen.app',
                  name: 'RamenClimber',
                );
              },
              icon: const Icon(Icons.g_mobiledata_rounded,
                  size: 30, color: RameenColors.primary),
              label: Text(state.t('Continue with Google', 'Lanjutkan dengan Google')),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EmailAuthScreen(
                      initialGoal: _selectedGoal,
                      isLogin: false,
                    ),
                  ),
                );
              },
              child: Text(
                state.t('Sign up with email', 'Daftar dengan email'),
                style: const TextStyle(
                  color: RameenColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              state.t(
                'By signing up, you agree to our Terms of Service and Privacy Policy.',
                'Dengan mendaftar, Anda menyetujui Ketentuan Layanan & Kebijakan Privasi.',
              ),
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.55),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final goals = [
      (Icons.track_changes_rounded, state.t('Pass the JLPT', 'Lulus ujian JLPT')),
      (Icons.chat_bubble_outline_rounded, state.t('Speak Japanese with confidence', 'Berbicara bahasa Jepang dengan percaya diri')),
      (Icons.work_outline_rounded, state.t('Use Japanese for work or life in Japan', 'Gunakan bahasa Jepang untuk kerja atau tinggal di Jepang')),
    ];

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 16),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EmailAuthScreen(
                              initialGoal: _selectedGoal,
                              isLogin: false,
                            ),
                          ),
                        ),
                        child: Text(
                          state.t('Skip', 'Lewati'),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? RameenColors.inkLight
                                : RameenColors.inkDark,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const RameenMascotBadge(size: 76),
                    const SizedBox(height: 14),
                    const RameenWordmark(fontSize: 38, showBadgeIcon: false),
                    const SizedBox(height: 22),
                    Text(
                      state.t('Master Japanese.', 'Kuasai Bahasa Jepang.'),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        height: 1.15,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      state.t('Pass JLPT.', 'Lulus JLPT.'),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: RameenColors.primary,
                        height: 1.15,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      state.t('What brings you to Rameen?',
                          'Apa tujuan Anda belajar di Rameen?'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.72),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    ...goals.map(
                      (g) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => _openAuthSheet(g.$2),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 18),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Theme.of(context).dividerColor,
                                width: 1.4,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: RameenColors.primaryLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(g.$1,
                                      color: RameenColors.primary, size: 22),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    g.$2,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.4),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EmailAuthScreen extends StatefulWidget {
  final String initialGoal;
  final bool isLogin;
  const EmailAuthScreen({
    super.key,
    required this.initialGoal,
    required this.isLogin,
  });

  @override
  State<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends State<EmailAuthScreen> {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@(?:[A-Za-z0-9\-]+\.)+[A-Za-z]{2,}$',
  );

  late bool _isLogin = widget.isLogin;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  bool get _hasMinLen => _passCtrl.text.length >= 8;
  bool get _validEmail => _emailRegex.hasMatch(_emailCtrl.text.trim());

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _showAuthError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _submitQuick() {
    final state = AppStateScope.of(context);
    final trimmed = _emailCtrl.text.trim();
    final email = _validEmail ? trimmed : 'learner@rameen.app';
    final name = email.split('@').first;
    state.completeOnboarding(
      goal: widget.initialGoal,
      userEmail: email,
      name: name.isEmpty ? 'RamenClimber' : name,
    );
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  void _submitEmailForm() {
    final state = AppStateScope.of(context);
    final email = _emailCtrl.text.trim();
    if (!_validEmail) {
      _showAuthError(state.t(
        'Please enter a valid email address.',
        'Masukkan alamat email yang valid.',
      ));
      return;
    }
    if (!_hasMinLen) {
      _showAuthError(state.t(
        'Password must be at least 8 characters.',
        'Kata sandi minimal 8 karakter.',
      ));
      return;
    }

    final derivedName = email.split('@').first;
    final cleanName = derivedName.isEmpty ? 'RamenClimber' : derivedName;

    if (_isLogin) {
      final status = state.verifyEmailLogin(
        userEmail: email,
        password: _passCtrl.text,
      );
      if (status == AuthLoginStatus.accountNotFound) {
        _showAuthError(state.t(
          'No account found for this email. Please create one first.',
          'Akun tidak ditemukan untuk email ini. Silakan daftar terlebih dahulu.',
        ));
        return;
      }
      if (status == AuthLoginStatus.wrongPassword) {
        _showAuthError(state.t(
          'Incorrect password. Please try again.',
          'Kata sandi salah. Silakan coba lagi.',
        ));
        return;
      }
      final sameUser = state.email.trim().toLowerCase() == email.toLowerCase();
      state.completeOnboarding(
        goal: widget.initialGoal,
        userEmail: email,
        name: sameUser ? null : cleanName,
        preserveExistingGoal: true,
      );
    } else {
      state.registerEmailAccount(
        goal: widget.initialGoal,
        userEmail: email,
        password: _passCtrl.text,
        name: cleanName,
      );
    }
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: RameenWordmark(fontSize: 30)),
            const SizedBox(height: 14),
            Text(
              _isLogin
                  ? state.t('Welcome back', 'Selamat datang kembali')
                  : state.t('Create Account', 'Buat Akun'),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              state.t(
                'Learn Japanese offline, master JLPT N5–N1, and practice every day.',
                'Belajar bahasa Jepang offline, kuasai JLPT N5–N1, dan berlatih setiap hari.',
              ),
              style: TextStyle(
                fontSize: 13.5,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: _submitQuick,
              icon: const Icon(Icons.g_mobiledata_rounded,
                  size: 30, color: RameenColors.primary),
              label: Text(
                _isLogin
                    ? state.t('Continue with Google', 'Lanjutkan dengan Google')
                    : state.t('Sign up with Google', 'Daftar dengan Google'),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    state.t('or', 'atau'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              obscureText: _obscure,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: state.t('Password', 'Kata sandi'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            if (!_isLogin) ...[
              const SizedBox(height: 10),
              _ValidationRow(
                ok: _hasMinLen,
                label: state.t('At least 8 characters', 'Minimal 8 karakter'),
              ),
              const SizedBox(height: 4),
              _ValidationRow(
                ok: _validEmail,
                label: state.t('Valid email address', 'Alamat email valid'),
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _submitEmailForm,
              child: Text(
                _isLogin
                    ? state.t('Log In', 'Masuk')
                    : state.t('Create Account', 'Buat Akun'),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => setState(() => _isLogin = !_isLogin),
              child: Text(
                _isLogin
                    ? state.t("Don't have an account? Create one", 'Belum punya akun? Daftar')
                    : state.t('Already have an account? Log in', 'Sudah punya akun? Masuk'),
                style: const TextStyle(
                  color: RameenColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValidationRow extends StatelessWidget {
  final bool ok;
  final String label;
  const _ValidationRow({required this.ok, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 18,
          color: ok
              ? RameenColors.jade
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            color: ok
                ? RameenColors.jade
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }
}
