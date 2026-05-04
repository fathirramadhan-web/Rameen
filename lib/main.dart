import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'state/app_state.dart';
import 'theme/rameen_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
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
                ? const MainShell()
                : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}
