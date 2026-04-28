import 'package:flutter/material.dart';
import 'core/rust_bridge.dart';
import 'screens/onboarding_screen.dart';
import 'state/app_state.dart';
import 'theme/rameen_theme.dart';
import 'widgets/rameen_brand.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.init();
  runApp(RameenApp(state: state));
}

class RameenApp extends StatelessWidget {
  final AppState state;
  const RameenApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: state,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          return MaterialApp(
            title: 'Rameen',
            debugShowCheckedModeBanner: false,
            themeMode: state.themeMode,
            theme: RameenTheme.light(textScale: state.textScale),
            darkTheme: RameenTheme.dark(textScale: state.textScale),
            home: state.onboardingComplete
                ? const _BootstrapScreen()
                : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}

class _BootstrapScreen extends StatelessWidget {
  const _BootstrapScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const RameenMascotBadge(size: 88),
            const SizedBox(height: 16),
            const RameenWordmark(fontSize: 34, showBadgeIcon: false),
            const SizedBox(height: 8),
            Text(
              RustCoreBridge.instance.coreVersion,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
