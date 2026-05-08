import 'package:flutter/material.dart';
import '../core/rust_bridge.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';
import '../widgets/level_chapter_sheets.dart';
import 'profile_tab.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.t('Settings', 'Pengaturan'),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
        children: [
          // YOUR PLAN Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR PLAN',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: RameenColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Rameen Open Edition',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 2),
                Text(
                  state.t(
                    'All JLPT N5–N1 features unlocked',
                    'Semua fitur JLPT N5–N1 terbuka',
                  ),
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.62),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => showPlanShowcaseSheet(context),
                  child: Text(state.t('See plans', 'Lihat paket')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Settings Group Card
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.person_outline_rounded,
                  title: state.t('Account', 'Akun'),
                  subtitle: state.t(
                    'Email, name and pixel avatar, sign out',
                    'Email, nama, avatar piksel, keluar',
                  ),
                  onTap: () => _openAccountSheet(context),
                ),
                const Divider(height: 1),
                _SettingsRow(
                  icon: Icons.school_outlined,
                  title: state.t('Learning', 'Belajar'),
                  subtitle: state.t(
                    'JLPT level, Gemini AI Coach, time limit, furigana',
                    'Level JLPT, Gemini AI Coach, batas waktu, furigana',
                  ),
                  onTap: () => _openLearningSheet(context),
                ),
                const Divider(height: 1),
                _SettingsRow(
                  icon: Icons.notifications_none_rounded,
                  title: state.t('Notifications', 'Notifikasi'),
                  subtitle: state.notificationsEnabled
                      ? state.t('Daily reminders ON', 'Pengingat harian AKTIF')
                      : state.t('Notifications OFF', 'Notifikasi MATI'),
                  onTap: () =>
                      state.setNotifications(!state.notificationsEnabled),
                ),
                const Divider(height: 1),
                _SettingsRow(
                  icon: Icons.widgets_outlined,
                  title: state.t('Home Screen widget', 'Widget Layar Utama'),
                  subtitle: state.t(
                    'See your streak without opening the app',
                    'Lihat streak belajar langsung di layar utama',
                  ),
                  onTap: () => _showWidgetPreview(context),
                ),
                const Divider(height: 1),
                _SettingsRow(
                  icon: Icons.contrast_rounded,
                  title: state.t('Display and language', 'Tampilan & bahasa'),
                  subtitle:
                      '${state.isId ? 'Bahasa Indonesia' : 'English'} · ${state.themeMode == ThemeMode.dark ? 'Dark' : 'Light'}',
                  onTap: () => _openDisplaySheet(context),
                ),
                const Divider(height: 1),
                _SettingsRow(
                  icon: Icons.shield_outlined,
                  title: state.t('Privacy', 'Privasi'),
                  subtitle: state.isProfilePublic
                      ? state.t('Public profile', 'Profil publik')
                      : state.t('Private profile', 'Profil privat'),
                  onTap: () =>
                      state.updateProfile(publicProfile: !state.isProfilePublic),
                ),
                const Divider(height: 1),
                _SettingsRow(
                  icon: Icons.help_outline_rounded,
                  title: state.t('Help and legal', 'Bantuan & legal'),
                  subtitle: state.t(
                    'Help, licenses, app version & about',
                    'Bantuan, lisensi, versi aplikasi & tentang',
                  ),
                  onTap: () => _showAboutDialog(context),
                ),
                const Divider(height: 1),
                _SettingsRow(
                  icon: Icons.share_outlined,
                  title: state.t('Invite friends', 'Ajak teman'),
                  subtitle: state.t(
                    'Share Rameen with friends learning Japanese.',
                    'Bagikan Rameen ke teman yang belajar bahasa Jepang.',
                  ),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Share link copied: https://github.com/fathirramadhan-web/Rameen'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openAccountSheet(BuildContext context) {
    final state = AppStateScope.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 18, 20, MediaQuery.of(ctx).padding.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(state.displayName),
              subtitle: Text(state.email),
            ),
            ListTile(
              leading: const Icon(Icons.face_retouching_natural_rounded,
                  color: RameenColors.primary),
              title: const Text('Customize Pixel Avatar'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout_rounded,
                  color: RameenColors.crimson),
              title: const Text('Sign out',
                  style: TextStyle(color: RameenColors.crimson)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
                state.signOut();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openLearningSheet(BuildContext context) {
    final state = AppStateScope.of(context);
    final apiCtrl = TextEditingController(text: state.geminiApiKey);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              22, 18, 22, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Learning Preferences',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show Furigana readings'),
                value: state.showFurigana,
                activeColor: RameenColors.primary,
                onChanged: (v) {
                  state.setFurigana(v);
                  setSheet(() {});
                },
              ),
              const SizedBox(height: 8),
              const Text('Drill per-question time limit',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [0, 10, 20, 30].map((sec) {
                  final sel = state.drillTimeLimitSec == sec;
                  return ChoiceChip(
                    label: Text(sec == 0 ? 'No limit' : '${sec}s'),
                    selected: sel,
                    selectedColor: RameenColors.primary,
                    labelStyle: TextStyle(color: sel ? Colors.white : null),
                    onSelected: (_) {
                      state.setDrillTimeLimit(sec);
                      setSheet(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: apiCtrl,
                decoration: InputDecoration(
                  labelText: 'Optional Gemini API Key (for live AI Talk)',
                  hintText: 'Leave empty to use built-in offline tutor',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () {
                  state.setGeminiApiKey(apiCtrl.text);
                  Navigator.pop(ctx);
                },
                child: const Text('Save Learning Settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openDisplaySheet(BuildContext context) {
    final state = AppStateScope.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              22, 18, 22, MediaQuery.of(ctx).padding.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Display & Language',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 14),
              const Text('Theme',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  (ThemeMode.light, 'Warm Washi Light'),
                  (ThemeMode.dark, 'Obsidian Dark'),
                  (ThemeMode.system, 'System'),
                ].map((m) {
                  final sel = state.themeMode == m.$1;
                  return ChoiceChip(
                    label: Text(m.$2),
                    selected: sel,
                    selectedColor: RameenColors.primary,
                    labelStyle: TextStyle(color: sel ? Colors.white : null),
                    onSelected: (_) {
                      state.setThemeMode(m.$1);
                      setSheet(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Interface Language',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ('en', 'English'),
                  ('id', 'Bahasa Indonesia'),
                ].map((l) {
                  final sel = state.appLanguage == l.$1;
                  return ChoiceChip(
                    label: Text(l.$2),
                    selected: sel,
                    selectedColor: RameenColors.primary,
                    labelStyle: TextStyle(color: sel ? Colors.white : null),
                    onSelected: (_) {
                      state.setLanguage(l.$1);
                      setSheet(() {});
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWidgetPreview(BuildContext context) {
    final state = AppStateScope.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Home Screen Widget Preview'),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [RameenColors.primary, RameenColors.primaryDark],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  color: RameenColors.amber, size: 38),
              const SizedBox(width: 12),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${state.streakDays} Day Streak',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18)),
                  Text('JLPT ${state.currentLevel.code} · ${state.totalXp} XP',
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Nice!')),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('About Rameen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Engine: ${RustCoreBridge.instance.coreVersion}'),
            Text(
                'Native FFI loaded: ${RustCoreBridge.instance.isNativeLoaded ? "YES (.so)" : "Fallback"}'),
            const SizedBox(height: 10),
            const Text(
              'Fonts: DotGothic16 & Klee One (SIL Open Font License 1.1).',
              style: TextStyle(fontSize: 12.5),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: Icon(icon,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72)),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 13,
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.62),
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
