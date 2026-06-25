import 'package:flutter/material.dart';
import '../core/rust_bridge.dart';
import '../data/curriculum_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';
import '../widgets/level_chapter_sheets.dart';
import '../widgets/rameen_brand.dart';

class LibraryTab extends StatefulWidget {
  const LibraryTab({super.key});

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  int _subTab = 0; // 0: My lists, 1: For you, 2: Following
  bool _editMode = false;
  bool _searching = false;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openWordList(String title, Color color, List<VocabItem> words,
      {String? customListId}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WordListDetailScreen(
          title: title,
          accent: color,
          words: words,
          customListId: customListId,
        ),
      ),
    );
  }

  void _showNewListDialog() {
    final state = AppStateScope.of(context);
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    int pickedColor = RameenColors.primary.toARGB32();
    final palette = [
      RameenColors.primary.toARGB32(),
      RameenColors.jade.toARGB32(),
      RameenColors.amber.toARGB32(),
      RameenColors.indigo.toARGB32(),
      RameenColors.crimson.toARGB32(),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            18,
            22,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.t('Create new word list', 'Buat daftar kata baru'),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: state.t('List name', 'Nama daftar'),
                  hintText: 'e.g. Tokyo Travel Words',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration: InputDecoration(
                  labelText: state.t('Description (optional)', 'Deskripsi'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: palette.map((c) {
                  final sel = c == pickedColor;
                  return GestureDetector(
                    onTap: () => setSheet(() => pickedColor = c),
                    child: Container(
                      width: 34,
                      height: 34,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: sel
                            ? Border.all(
                                color: Theme.of(ctx).colorScheme.onSurface,
                                width: 3)
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  state.createCustomList(
                    nameCtrl.text.trim(),
                    descCtrl.text.trim().isEmpty
                        ? 'Custom Rameen wordbook'
                        : descCtrl.text.trim(),
                    pickedColor,
                  );
                  Navigator.pop(ctx);
                },
                child: Text(state.t('Create List', 'Buat Daftar')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final query = _searchCtrl.text.trim();

    return Column(
      children: [
        RameenCurvedHeader(
          title: state.t('Library', 'Pustaka'),
          jpTag: 'ことば',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LevelPillButton(
                level: state.currentLevel,
                onColoredHeader: true,
                onTap: () => showLevelSelectorSheet(context),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: _searching
                    ? state.t('Close search', 'Tutup pencarian')
                    : state.t('Search vocabulary', 'Cari kosakata'),
                onPressed: () => setState(() {
                  _searching = !_searching;
                  if (!_searching) _searchCtrl.clear();
                }),
                icon: Icon(
                  _searching ? Icons.close_rounded : Icons.search_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          bottom: _searching
              ? TextField(
                  controller: _searchCtrl,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: state.t(
                      'Search Japanese, kana, romaji (e.g. taberu)...',
                      'Cari kanji, kana, atau romaji (mis. taberu)...',
                    ),
                    hintStyle:
                        TextStyle(color: Colors.white.withValues(alpha: 0.72)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.16),
                    prefixIcon:
                        const Icon(Icons.search_rounded, color: Colors.white),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                )
              : null,
        ),

        // Sub-tab bar (My lists / For you / Following)
        if (query.isEmpty)
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Row(
              children: [
                for (final item in [
                  (0, state.t('My lists', 'Daftar saya')),
                  (1, state.t('For you', 'Untuk Anda')),
                  (2, state.t('Following', 'Mengikuti')),
                ])
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _subTab = item.$1),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            child: Text(
                              item.$2,
                              style: TextStyle(
                                fontWeight: _subTab == item.$1
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                fontSize: 14.5,
                                color: _subTab == item.$1
                                    ? Theme.of(context).colorScheme.onSurface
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
                              color: _subTab == item.$1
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

        // Content body
        Expanded(
          child: query.isNotEmpty
              ? _buildSearchResults(context, query)
              : _subTab == 0
                  ? _buildMyLists(context)
                  : _subTab == 1
                      ? _buildCommunityFeed(context, onlyFollowing: false)
                      : _buildCommunityFeed(context, onlyFollowing: true),
        ),
      ],
    );
  }

  Widget _buildSearchResults(BuildContext context, String query) {
    final state = AppStateScope.of(context);
    final matches = CurriculumData.vocabBank.where((v) {
      final meaning = '${v.meaningEn} ${v.meaningId}';
      return RustCoreBridge.instance
          .matchesQuery(query, v.japanese, v.reading, meaning);
    }).toList();

    if (matches.isEmpty) {
      return Center(
        child: Text(
          state.t('No words matched "$query"', 'Tidak ada kata cocok "$query"'),
          style: TextStyle(
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
      itemCount: matches.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final v = matches[idx];
        final isStarred = state.bookmarkedWordIds.contains(v.id);
        return Card(
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            title: Row(
              children: [
                Text(
                  v.japanese,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'KleeOne',
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${v.reading} · ${RustCoreBridge.instance.kanaToRomaji(v.reading)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(state.isId ? v.meaningId : v.meaningEn),
            ),
            trailing: IconButton(
              tooltip: isStarred
                  ? state.t('Remove bookmark', 'Hapus favorit')
                  : state.t('Bookmark word', 'Simpan favorit'),
              icon: Icon(
                isStarred ? Icons.star_rounded : Icons.star_outline_rounded,
                color: RameenColors.amber,
              ),
              onPressed: () => state.toggleBookmark(v.id),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMyLists(BuildContext context) {
    final state = AppStateScope.of(context);
    final learnedWords = state.learnedWordIds
        .map(CurriculumData.vocabById)
        .whereType<VocabItem>()
        .toList();
    final missedWords = state.missedWordIds
        .map(CurriculumData.vocabById)
        .whereType<VocabItem>()
        .toList();
    final bookmarkedWords = state.bookmarkedWordIds
        .map(CurriculumData.vocabById)
        .whereType<VocabItem>()
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
      children: [
        Row(
          children: [
            Text(
              state.t('Your lists', 'Daftar Anda'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => setState(() => _editMode = !_editMode),
              child: Text(
                _editMode ? state.t('Done', 'Selesai') : state.t('Edit', 'Ubah'),
                style: const TextStyle(
                  color: RameenColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 16,
          childAspectRatio: 0.78,
          children: [
            _WordbookGridTile(
              title: state.t('Words learned', 'Kata dikuasai'),
              subtitle: state.t(
                'Words you get right in lessons collect here.',
                'Kata yang benar saat latihan terkumpul di sini.',
              ),
              count: learnedWords.length,
              color: RameenColors.jade,
              icon: Icons.menu_book_rounded,
              onTap: () => _openWordList(
                state.t('Words learned', 'Kata dikuasai'),
                RameenColors.jade,
                learnedWords.isEmpty
                    ? CurriculumData.vocabBank.take(6).toList()
                    : learnedWords,
              ),
            ),
            _WordbookGridTile(
              title: state.t('Words you missed', 'Kata terlewat'),
              subtitle: state.t(
                'Words you miss land here for spaced review.',
                'Kata yang salah masuk sini untuk diulang.',
              ),
              count: missedWords.length,
              color: RameenColors.crimson,
              icon: Icons.close_rounded,
              onTap: () => _openWordList(
                state.t('Words you missed', 'Kata terlewat'),
                RameenColors.crimson,
                missedWords,
              ),
            ),
            _WordbookGridTile(
              title: state.t('Bookmarks', 'Favorit'),
              subtitle: state.t(
                'Tap ★ on any word to keep it handy.',
                'Ketuk ★ pada kata mana pun untuk menyimpan.',
              ),
              count: bookmarkedWords.length,
              color: RameenColors.amber,
              icon: Icons.star_rounded,
              onTap: () => _openWordList(
                state.t('Bookmarks', 'Favorit'),
                RameenColors.amber,
                bookmarkedWords,
              ),
            ),
            ...state.customLists.map((cl) {
              final words = cl.wordIds
                  .map(CurriculumData.vocabById)
                  .whereType<VocabItem>()
                  .toList();
              return Stack(
                children: [
                  _WordbookGridTile(
                    title: cl.name,
                    subtitle: cl.description,
                    count: words.length,
                    color: Color(cl.colorValue),
                    icon: Icons.folder_special_rounded,
                    onTap: () => _openWordList(
                      cl.name,
                      Color(cl.colorValue),
                      words,
                      customListId: cl.id,
                    ),
                  ),
                  if (_editMode)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: GestureDetector(
                        onTap: () => state.deleteCustomList(cl.id),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.black87,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.delete_outline_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                ],
              );
            }),
            // + New list dashed box
            GestureDetector(
              onTap: _showNewListDialog,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 112,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: RameenColors.primary.withValues(alpha: 0.45),
                        width: 1.8,
                      ),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add_rounded,
                              color: RameenColors.primary),
                          const SizedBox(width: 4),
                          Text(
                            state.t('New list', 'Daftar baru'),
                            style: const TextStyle(
                              color: RameenColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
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
        const SizedBox(height: 12),
        // Quick Browse All JLPT Vocabulary Button
        OutlinedButton.icon(
          onPressed: () => _openWordList(
            'All ${state.currentLevel.code} Vocabulary',
            RameenColors.primary,
            CurriculumData.vocabBank
                .where((v) => v.level == state.currentLevel)
                .toList(),
          ),
          icon: const Icon(Icons.explore_outlined, color: RameenColors.primary),
          label: Text(
            state.t(
              'Browse all ${state.currentLevel.code} vocabulary & flashcards',
              'Jelajahi semua kosakata ${state.currentLevel.code} & flashcard',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommunityFeed(BuildContext context,
      {required bool onlyFollowing}) {
    final state = AppStateScope.of(context);
    final items = onlyFollowing
        ? CurriculumData.communityLists
            .where((c) => state.followedAuthors.contains(c.author))
            .toList()
        : CurriculumData.communityLists;

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline_rounded,
                  size: 52, color: RameenColors.primary),
              const SizedBox(height: 12),
              Text(
                state.t('Not following anyone yet', 'Belum mengikuti siapa pun'),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                state.t(
                  'Follow creators in "For you" to see their curated JLPT wordbooks here.',
                  'Ikuti kreator di "Untuk Anda" agar daftar kata mereka tampil di sini.',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => setState(() => _subTab = 1),
                child: Text(state.t('Explore For you', 'Jelajahi Untuk Anda')),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 18),
      itemBuilder: (_, idx) {
        final c = items[idx];
        final liked = state.likedCommunityIds.contains(c.id);
        final saved = state.savedCommunityIds.contains(c.id);
        final following = state.followedAuthors.contains(c.author);
        final words = c.wordIds
            .map(CurriculumData.vocabById)
            .whereType<VocabItem>()
            .toList();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PixelAvatarWidget(
                    config: AvatarConfig(
                      hairStyle: (idx * 3) % 11,
                      shirtColorValue: c.colorValue,
                    ),
                    size: 38,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: RameenColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                c.author,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '· ${c.postedAgo}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.t('Published a list', 'Menerbitkan daftar'),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: following
                          ? RameenColors.primaryLight
                          : RameenColors.inkDark,
                      foregroundColor:
                          following ? RameenColors.primary : Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    onPressed: () => state.toggleFollowAuthor(c.author),
                    child: Text(following ? 'Following' : '+ Follow'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () =>
                    _openWordList(c.title, Color(c.colorValue), words),
                child: Container(
                  width: double.infinity,
                  height: 156,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Color(c.colorValue),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              c.coverJapanese,
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1C1917),
                                fontFamily: 'KleeOne',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              c.coverSamples,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2D2520),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Text(
                          state.formatWordCount(words.length),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                            color: Color(0xFF1C1917),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                c.title,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Saved by ${c.savedCount + (saved ? 1 : 0)} people · ${c.tags.join(' ')}',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => state.toggleLikeCommunity(c.id),
                    icon: Icon(
                      liked ? Icons.favorite_rounded : Icons.favorite_border,
                      color: liked ? RameenColors.crimson : null,
                      size: 20,
                    ),
                    label: Text('${c.likes + (liked ? 1 : 0)}'),
                  ),
                  TextButton.icon(
                    onPressed: () => state.toggleSaveCommunity(c.id),
                    icon: Icon(
                      saved ? Icons.bookmark_rounded : Icons.bookmark_border,
                      color: saved ? RameenColors.primary : null,
                      size: 20,
                    ),
                    label: Text(saved ? 'Saved' : 'Save'),
                  ),
                  IconButton(
                    tooltip: state.t('Share word list', 'Bagikan daftar kata'),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Link copied for "${c.title}"')),
                      );
                    },
                    icon: const Icon(Icons.share_outlined, size: 20),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WordbookGridTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final int count;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _WordbookGridTile({
    required this.title,
    required this.subtitle,
    required this.count,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 112,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  bottom: 0,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 2,
                  child: Text(
                    state.formatWordCount(count),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Word List Detail + Rust SM-2 Flashcard Session
class WordListDetailScreen extends StatelessWidget {
  final String title;
  final Color accent;
  final List<VocabItem> words;
  final String? customListId;

  const WordListDetailScreen({
    super.key,
    required this.title,
    required this.accent,
    required this.words,
    this.customListId,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final effectiveWords = customListId != null
        ? state.customLists
            .firstWhere((l) => l.id == customListId,
                orElse: () => CustomWordList(
                      id: customListId!,
                      name: title,
                      description: '',
                      colorValue: accent.toARGB32(),
                      wordIds: const [],
                    ))
            .wordIds
            .map(CurriculumData.vocabById)
            .whereType<VocabItem>()
            .toList()
        : words;

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (customListId != null)
            IconButton(
              tooltip: state.t('Add words', 'Tambah kata'),
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: () => _showAddWordPicker(context, customListId!),
            ),
        ],
      ),
      body: effectiveWords.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.menu_book_rounded, size: 54, color: accent),
                    const SizedBox(height: 12),
                    const Text(
                      'No words in this list yet',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Complete drills, bookmark words with ★, or add from the JLPT bank.',
                      textAlign: TextAlign.center,
                    ),
                    if (customListId != null) ...[
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () =>
                            _showAddWordPicker(context, customListId!),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add Words'),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      iconColor: Colors.white,
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            Sm2FlashcardScreen(words: effectiveWords, title: title),
                      ),
                    ),
                    icon: const Icon(Icons.style_rounded, color: Colors.white),
                    label: Text(
                      state.t(
                        'Study ${state.formatWordCount(effectiveWords.length, capitalized: true)} · Flashcards',
                        'Pelajari ${state.formatWordCount(effectiveWords.length)} · Flashcard',
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    itemCount: effectiveWords.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final v = effectiveWords[idx];
                      final starred = state.bookmarkedWordIds.contains(v.id);
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          v.japanese,
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            fontFamily: 'KleeOne',
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          '${v.reading} (${RustCoreBridge.instance.kanaToRomaji(v.reading)})',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: 0.6),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      state.isId ? v.meaningId : v.meaningEn,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      v.exampleJp,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.65),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: starred
                                    ? state.t('Remove bookmark', 'Hapus favorit')
                                    : state.t('Bookmark word', 'Simpan favorit'),
                                icon: Icon(
                                  starred
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: RameenColors.amber,
                                ),
                                onPressed: () => state.toggleBookmark(v.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  void _showAddWordPicker(BuildContext context, String listId) {
    final state = AppStateScope.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, ctrl) => ListView.builder(
          controller: ctrl,
          padding: const EdgeInsets.all(16),
          itemCount: CurriculumData.vocabBank.length,
          itemBuilder: (_, idx) {
            final v = CurriculumData.vocabBank[idx];
            return ListTile(
              title: Text('${v.japanese} (${v.reading})'),
              subtitle: Text(v.meaningEn),
              trailing: const Icon(Icons.add_circle_outline_rounded,
                  color: RameenColors.primary),
              onTap: () {
                state.addWordToCustomList(listId, v.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Added ${v.japanese} to list')),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class Sm2FlashcardScreen extends StatefulWidget {
  final List<VocabItem> words;
  final String title;
  const Sm2FlashcardScreen({
    super.key,
    required this.words,
    required this.title,
  });

  @override
  State<Sm2FlashcardScreen> createState() => _Sm2FlashcardScreenState();
}

class _Sm2FlashcardScreenState extends State<Sm2FlashcardScreen> {
  int _idx = 0;
  bool _revealed = false;
  String? _lastSrsNote;

  void _rate(int quality) {
    final state = AppStateScope.of(context);
    final word = widget.words[_idx];
    final prev = state.getWordSrsState(word.id);
    final res = RustCoreBridge.instance.computeSm2(
      repetitions: (prev['repetitions'] as num?)?.toInt() ?? 0,
      intervalDays: (prev['interval_days'] as num?)?.toInt() ?? 0,
      easeFactor: (prev['ease_factor'] as num?)?.toDouble() ?? 2.5,
      quality: quality,
    );
    state.saveWordSrsState(word.id, res);
    if (quality >= 3) {
      state.learnedWordIds.add(word.id);
      state.missedWordIds.remove(word.id);
      state.addXp(10);
    } else {
      state.recordArcadeMiss(word.id);
    }

    setState(() {
      _lastSrsNote =
          'Next review: ${res['next_label']} · Mastery ${res['mastery_percent']}%';
      if (_idx + 1 < widget.words.length) {
        _idx += 1;
        _revealed = false;
      } else {
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.words[_idx];
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} · ${_idx + 1}/${widget.words.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (_lastSrsNote != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: RameenColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _lastSrsNote!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: RameenColors.primaryDark,
                  ),
                ),
              ),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _revealed = !_revealed),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: RameenColors.primary.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        v.japanese,
                        style: const TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'KleeOne',
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_revealed) ...[
                        Text(
                          '${v.reading} · ${RustCoreBridge.instance.kanaToRomaji(v.reading)}',
                          style: const TextStyle(
                            fontSize: 18,
                            color: RameenColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          v.meaningEn,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          v.meaningId,
                          style: TextStyle(
                            fontSize: 16,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.65),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Text(v.exampleJp,
                                  style: const TextStyle(
                                      fontSize: 15, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(v.exampleEn,
                                  style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                      ] else
                        Text(
                          'Tap card to reveal reading & meaning',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (_revealed)
              Row(
                children: [
                  for (final btn in [
                    (0, 'Again', RameenColors.crimson),
                    (3, 'Hard', RameenColors.amber),
                    (4, 'Good', RameenColors.jade),
                    (5, 'Easy', RameenColors.primary),
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: btn.$3,
                            minimumSize: const Size.fromHeight(48),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () => _rate(btn.$1),
                          child: Text(btn.$2,
                              style: const TextStyle(fontSize: 13.5)),
                        ),
                      ),
                    ),
                ],
              )
            else
              ElevatedButton(
                onPressed: () => setState(() => _revealed = true),
                child: const Text('Reveal Answer'),
              ),
          ],
        ),
      ),
    );
  }
}
