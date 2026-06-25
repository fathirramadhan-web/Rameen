import 'dart:math';
import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';
import '../widgets/rameen_brand.dart';
import 'settings_screen.dart';

class ProfileTab extends StatefulWidget {
  final int initialSubTab; // 0 Posts, 1 Lists, 2 Stamps
  final VoidCallback onStartNextStep;

  const ProfileTab({
    super.key,
    this.initialSubTab = 0,
    required this.onStartNextStep,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late int _subTab = widget.initialSubTab;

  @override
  void didUpdateWidget(covariant ProfileTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSubTab != widget.initialSubTab) {
      _subTab = widget.initialSubTab;
    }
  }

  void _showNotificationsSheet() {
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.t('Notifications', 'Notifikasi'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: RameenColors.primaryLight,
                child: Icon(Icons.local_fire_department_rounded,
                    color: RameenColors.primary),
              ),
              title: Text(
                  state.t('Welcome to Rameen!', 'Selamat datang di Rameen!')),
              subtitle: Text(state.t(
                'Complete 1 daily drill to unlock your next Japanese stamp.',
                'Selesaikan 1 latihan harian untuk membuka stempel Jepang berikutnya.',
              )),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: RameenColors.amberLight,
                child: Icon(Icons.radio_rounded, color: RameenColors.amber),
              ),
              title: Text(state.t('Rameen Radio #1 is ON AIR',
                  'Rameen Radio #1 SEDANG MENGUDARA')),
              subtitle: Text(state.t(
                'Listen to "新しいへや" with live Japanese transcript.',
                'Dengarkan "新しいへや" dengan transkrip Jepang langsung.',
              )),
            ),
          ],
        ),
      ),
    );
  }

  void _showNewPostDialog() {
    final ctrl = TextEditingController();
    final state = AppStateScope.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.t('Share study update', 'Bagikan progres belajar')),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: state.t(
              'e.g. Just finished Hiragana Lesson 1 on Rameen! 🍜',
              'mis. Baru selesai Pelajaran 1 Hiragana di Rameen! 🍜',
            ),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(state.t('Cancel', 'Batal'))),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                state.addPost(ctrl.text.trim());
                Navigator.pop(ctx);
              }
            },
            child: Text(state.t('Post', 'Kirim')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: state.t('Notifications', 'Notifikasi'),
                        onPressed: _showNotificationsSheet,
                        icon: const Icon(Icons.notifications_none_rounded,
                            size: 26),
                      ),
                      IconButton(
                        tooltip: state.t('Settings', 'Pengaturan'),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SettingsScreen()),
                        ),
                        icon: const Icon(Icons.settings_outlined, size: 26),
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      PixelAvatarWidget(config: state.avatar, size: 78),
                      const Spacer(),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(126, 44),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const EditProfileScreen()),
                        ),
                        child: Text(state.t('Edit profile', 'Ubah profil')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        state.displayName,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        state.isProfilePublic
                            ? Icons.public_rounded
                            : Icons.lock_outline_rounded,
                        size: 19,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.bio,
                    style: TextStyle(
                      fontSize: 14.5,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: RameenColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.track_changes_rounded,
                            size: 14, color: RameenColors.primary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            state.userGoal,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: RameenColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Quick Stats Strip
                  Row(
                    children: [
                      _MiniStatPill(
                          icon: Icons.local_fire_department_rounded,
                          color: RameenColors.primary,
                          label: state.t('${state.streakDays}d streak',
                              'Streak ${state.streakDays}h')),
                      const SizedBox(width: 8),
                      _MiniStatPill(
                          icon: Icons.bolt_rounded,
                          color: RameenColors.amber,
                          label: '${state.totalXp} XP'),
                      const SizedBox(width: 8),
                      _MiniStatPill(
                          icon: Icons.approval_rounded,
                          color: RameenColors.jade,
                          label: state.t(
                            '${state.unlockedStampIds.length}/${CurriculumData.allStamps.length} stamps',
                            '${state.unlockedStampIds.length}/${CurriculumData.allStamps.length} stempel',
                          )),
                    ],
                  ),

                  if (!state.isProfilePublic) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const CircleAvatar(
                                backgroundColor: RameenColors.primaryLight,
                                child: Icon(Icons.lock_outline_rounded,
                                    color: RameenColors.primary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t('Only you can see your profile',
                                          'Hanya Anda yang melihat profil ini'),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      state.t(
                                        'Make it public to share your posts and word lists with a link.',
                                        'Ubah ke publik untuk berbagi progres & daftar kata.',
                                      ),
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.62),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () =>
                                state.updateProfile(publicProfile: true),
                            child: Text(state.t('Make public', 'Jadikan publik')),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),
                  // 3 Sub-tabs: Posts | Lists | Stamps
                  Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom:
                            BorderSide(color: Theme.of(context).dividerColor),
                      ),
                    ),
                    child: Row(
                      children: [
                        for (final t in [
                          (0, state.t('Posts', 'Postingan')),
                          (1, state.t('Lists', 'Daftar')),
                          (2, state.t('Stamps', 'Stempel')),
                        ])
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => _subTab = t.$1),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    child: Text(
                                      t.$2,
                                      style: TextStyle(
                                        fontWeight: _subTab == t.$1
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: _subTab == t.$1
                                            ? Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                            : Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: 0.55),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    height: 3,
                                    width: 56,
                                    decoration: BoxDecoration(
                                      color: _subTab == t.$1
                                          ? RameenColors.primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 110),
            sliver: SliverToBoxAdapter(
              child: _subTab == 0
                  ? _buildPostsTab(context)
                  : _subTab == 1
                      ? _buildListsTab(context)
                      : _buildStampsTab(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsTab(BuildContext context) {
    final state = AppStateScope.of(context);
    return Column(
      children: [
        OutlinedButton.icon(
          onPressed: _showNewPostDialog,
          icon: const Icon(Icons.edit_note_rounded, color: RameenColors.primary),
          label: Text(state.t('Share a study milestone', 'Bagikan progres belajar')),
        ),
        const SizedBox(height: 14),
        if (state.userPosts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Text(
              state.t('No posts yet.', 'Belum ada postingan.'),
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.55),
              ),
            ),
          )
        else
          ...state.userPosts.map(
            (p) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: PixelAvatarWidget(config: state.avatar, size: 40),
                title: Text(p['text'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${p['date']} · JLPT ${p['level']}'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildListsTab(BuildContext context) {
    final state = AppStateScope.of(context);
    if (state.customLists.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: Text(
            state.t(
              'Create custom word lists in Library and they will appear here.',
              'Buat daftar kata di Pustaka agar tampil di sini.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
        ),
      );
    }
    return Column(
      children: state.customLists
          .map(
            (l) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(l.colorValue),
                  child: const Icon(Icons.folder_rounded, color: Colors.white),
                ),
                title: Text(l.name,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(
                    '${state.formatWordCount(l.wordIds.length)} · ${l.description}'),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildStampsTab(BuildContext context) {
    final state = AppStateScope.of(context);
    final categories = CurriculumData.allStamps.map((s) => s.category).toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Next Step Stamp Goal Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: RameenColors.primaryLight,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: RameenColors.primary,
                          width: 2,
                          style: BorderStyle.solid),
                    ),
                    alignment: Alignment.center,
                    child: const Text('?',
                        style: TextStyle(
                            color: RameenColors.primary,
                            fontWeight: FontWeight.w900,
                            fontSize: 22)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.t('Stamps: ${state.unlockedStampIds.length} / ${CurriculumData.allStamps.length}',
                              'Stempel: ${state.unlockedStampIds.length} / ${CurriculumData.allStamps.length}'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 17),
                        ),
                        Text(
                          state.t('Finish a drill step to collect a new Japanese stamp!',
                              'Selesaikan 1 latihan untuk membuka stempel Jepang baru!'),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.62),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: widget.onStartNextStep,
                child: Text(state.t('Start next step', 'Mulai langkah berikutnya')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Category Grids (Japanese Cuisine, Wagashi Sweets, Tradition, Landmarks)
        ...categories.map((cat) {
          final items = CurriculumData.allStamps
              .where((s) => s.category == cat)
              .toList();
          final got =
              items.where((s) => state.unlockedStampIds.contains(s.id)).length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(cat,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w900)),
                  const Spacer(),
                  Text(
                    '$got / ${items.length}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.85,
                ),
                itemCount: items.length,
                itemBuilder: (_, idx) {
                  final st = items[idx];
                  final unlocked = state.unlockedStampIds.contains(st.id);
                  return Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: unlocked
                              ? st.tint.withValues(alpha: 0.16)
                              : Theme.of(context).colorScheme.surface,
                          border: Border.all(
                            color: unlocked
                                ? st.tint
                                : Theme.of(context).dividerColor,
                            width: unlocked ? 2.4 : 1.5,
                          ),
                        ),
                        child: Icon(
                          st.icon,
                          size: 30,
                          color: unlocked
                              ? st.tint
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.22),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        unlocked ? st.nameJp : '???',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              unlocked ? FontWeight.w800 : FontWeight.w500,
                          color: unlocked
                              ? null
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.4),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          );
        }),
      ],
    );
  }
}

class _MiniStatPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  const _MiniStatPill(
      {required this.icon, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(label,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// Pixel Avatar Customizer & Profile Editor (matches Udoon's Edit Profile screen)
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late AvatarConfig _draft;
  late TextEditingController _nameCtrl;
  late TextEditingController _bioCtrl;
  bool _initialized = false;

  static const _hairColors = [
    0xFF1F1C1A,
    0xFF3E2723,
    0xFF6B3E26,
    0xFF8D5524,
    0xFFE5B94E,
    0xFFD95B26,
    0xFF9E9E9E,
    0xFFEAE3DA,
    0xFF3A6BD6,
    0xFFE772A4,
  ];
  static const _skinColors = [
    0xFFFFDFC4,
    0xFFF2C9A0,
    0xFFD8A074,
    0xFFA46A44,
    0xFF633B22,
  ];
  static const _shirtColors = [
    0xFFD94826,
    0xFFE89B2D,
    0xFF267D52,
    0xFF38579A,
    0xFF7B4397,
    0xFF2B2521,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = AppStateScope.of(context);
      _draft = state.avatar;
      _nameCtrl = TextEditingController(text: state.displayName);
      _bioCtrl = TextEditingController(text: state.bio);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _shuffle() {
    final rng = Random();
    setState(() {
      _draft = AvatarConfig(
        hairStyle: rng.nextInt(11),
        hairColorValue: _hairColors[rng.nextInt(_hairColors.length)],
        skinColorValue: _skinColors[rng.nextInt(_skinColors.length)],
        shirtColorValue: _shirtColors[rng.nextInt(_shirtColors.length)],
        eyeStyle: rng.nextInt(4),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: state.t('Close', 'Tutup'),
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(state.t('Edit profile', 'Ubah profil'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: RameenColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                state.updateProfile(
                  name: _nameCtrl.text,
                  newBio: _bioCtrl.text,
                  newAvatar: _draft,
                );
                Navigator.pop(context);
              },
              child: Text(state.t('Save', 'Simpan')),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        children: [
          Row(
            children: [
              PixelAvatarWidget(config: _draft, size: 96),
              const Spacer(),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(124, 46)),
                onPressed: _shuffle,
                icon: const Icon(Icons.shuffle_rounded,
                    color: RameenColors.primary),
                label: Text(state.t('Shuffle', 'Acak'),
                    style: const TextStyle(color: RameenColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: state.t('Display name', 'Nama tampilan'),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bioCtrl,
            decoration: InputDecoration(
              labelText: 'Bio',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 22),
          const Text('Avatar',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(
            state.t(
              'Shown on the Mt. Fuji climb path, Arcade games, and your profile.',
              'Ditampilkan di jalur pendakian Gunung Fuji, game Arkade, dan profil Anda.',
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

          // Hair Style Grid (11 styles)
          Text(state.t('Hair', 'Rambut'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(11, (i) {
              final sel = _draft.hairStyle == i;
              return GestureDetector(
                onTap: () => setState(() => _draft = _draft.copyWith(hairStyle: i)),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: sel
                          ? RameenColors.primary
                          : Theme.of(context).dividerColor,
                      width: sel ? 2.5 : 1.2,
                    ),
                  ),
                  child: PixelAvatarWidget(
                    config: _draft.copyWith(hairStyle: i),
                    size: 48,
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 20),
          Text(state.t('Hair color', 'Warna rambut'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          _ColorSwatchRow(
            colors: _hairColors,
            selected: _draft.hairColorValue,
            onSelect: (c) =>
                setState(() => _draft = _draft.copyWith(hairColorValue: c)),
          ),

          const SizedBox(height: 20),
          Text(state.t('Eyes', 'Mata'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Row(
            children: List.generate(4, (i) {
              final sel = _draft.eyeStyle == i;
              return GestureDetector(
                onTap: () => setState(() => _draft = _draft.copyWith(eyeStyle: i)),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: sel
                          ? RameenColors.primary
                          : Theme.of(context).dividerColor,
                      width: sel ? 2.5 : 1.2,
                    ),
                  ),
                  child: PixelAvatarWidget(
                    config: _draft.copyWith(eyeStyle: i),
                    size: 46,
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 20),
          Text(state.t('Skin tone', 'Warna kulit'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          _ColorSwatchRow(
            colors: _skinColors,
            selected: _draft.skinColorValue,
            onSelect: (c) =>
                setState(() => _draft = _draft.copyWith(skinColorValue: c)),
          ),

          const SizedBox(height: 20),
          Text(state.t('Outfit color', 'Warna pakaian'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          _ColorSwatchRow(
            colors: _shirtColors,
            selected: _draft.shirtColorValue,
            onSelect: (c) =>
                setState(() => _draft = _draft.copyWith(shirtColorValue: c)),
          ),
        ],
      ),
    );
  }
}

class _ColorSwatchRow extends StatelessWidget {
  final List<int> colors;
  final int selected;
  final ValueChanged<int> onSelect;

  const _ColorSwatchRow({
    required this.colors,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: colors.map((c) {
        final sel = c == selected;
        return GestureDetector(
          onTap: () => onSelect(c),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Color(c),
              shape: BoxShape.circle,
              border: Border.all(
                color: sel
                    ? RameenColors.primary
                    : Theme.of(context).dividerColor,
                width: sel ? 3.5 : 1.2,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
