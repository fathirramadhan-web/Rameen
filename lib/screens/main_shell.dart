import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';
import 'home_tab.dart';
import 'library_tab.dart';
import 'mock_test_tab.dart';
import 'playground_tab.dart';
import 'profile_tab.dart';
import 'settings_screen.dart';
import 'talk_tab.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  int _profileSubTab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final pages = [
      HomeTab(
        onOpenProfile: () => setState(() {
          _profileSubTab = 0;
          _index = 5;
        }),
        onOpenStamps: () => setState(() {
          _profileSubTab = 2;
          _index = 5;
        }),
        onOpenSettings: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ),
        onOpenMockTest: () => setState(() => _index = 4),
      ),
      const LibraryTab(),
      const PlaygroundTab(),
      const TalkTab(),
      const MockTestTab(),
      ProfileTab(
        initialSubTab: _profileSubTab,
        onStartNextStep: () => setState(() => _index = 0),
      ),
    ];

    final navItems = [
      (Icons.home_outlined, Icons.home_rounded, state.t('Home', 'Beranda')),
      (Icons.library_books_outlined, Icons.library_books_rounded, state.t('Library', 'Pustaka')),
      (Icons.sports_esports_outlined, Icons.sports_esports_rounded, state.t('Play', 'Main')),
      (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, state.t('Talk', 'Bicara')),
      (Icons.description_outlined, Icons.description_rounded, state.t('Mock', 'Ujian')),
      (Icons.person_outline_rounded, Icons.person_rounded, state.t('Profile', 'Profil')),
    ];

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: _index, children: pages),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingMiniRadioBar(),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: navItems.asMap().entries.map((e) {
                final active = e.key == _index;
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _index = e.key),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          active ? e.value.$2 : e.value.$1,
                          size: 23,
                          color: active
                              ? RameenColors.primary
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.55),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          e.value.$3,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                active ? FontWeight.w800 : FontWeight.w600,
                            color: active
                                ? RameenColors.primary
                                : Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.58),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
