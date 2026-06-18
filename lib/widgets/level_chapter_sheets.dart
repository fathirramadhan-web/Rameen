import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';

/// Bottom sheet to select JLPT level (N5–N1) + 2-minute kana skip test CTA
Future<void> showLevelSelectorSheet(
  BuildContext context, {
  VoidCallback? onStartSkipTest,
}) {
  final state = AppStateScope.of(context);
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        22,
        14,
        22,
        MediaQuery.of(ctx).padding.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(ctx).dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            state.t('Select Level', 'Pilih Level'),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            state.t('Choose what you want to study', 'Pilih target belajar Anda'),
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 16),
          if (onStartSkipTest != null &&
              state.currentLevel == JlptLevel.n5 &&
              (!state.isChapterCompleted(
                      CurriculumData.chaptersForLevel(JlptLevel.n5)[0]) ||
                  !state.isChapterCompleted(
                      CurriculumData.chaptersForLevel(JlptLevel.n5)[1]))) ...[
            InkWell(
              onTap: () {
                Navigator.pop(ctx);
                onStartSkipTest.call();
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: RameenColors.primaryLight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: RameenColors.primary, width: 1.5),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.t(
                              'Can you already read hiragana and katakana?',
                              'Sudah bisa membaca hiragana dan katakana?',
                            ),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: RameenColors.inkDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            state.t(
                              'Take a 2-minute test and skip ahead',
                              'Ikuti tes 2 menit dan langsung lompat bab',
                            ),
                            style: const TextStyle(
                              fontSize: 13,
                              color: RameenColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: RameenColors.primary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          ...JlptLevel.values.map((lvl) {
            final selected = state.currentLevel == lvl;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                onTap: () {
                  state.setLevel(lvl);
                  Navigator.pop(ctx);
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    color: selected
                        ? RameenColors.primary.withValues(alpha: 0.11)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: lvl.badgeColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          lvl.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          state.isId ? lvl.labelId : lvl.labelEn,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (selected)
                        const Icon(Icons.check_rounded,
                            color: RameenColors.primary),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(state.t('Close', 'Tutup')),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Bottom sheet to pick a study chapter on the Home mountain path
Future<void> showChapterPickerSheet(BuildContext context) {
  final state = AppStateScope.of(context);
  String? lockedWarning;

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: RameenColors.primary, width: 2),
    ),
    builder: (ctx) => AnimatedBuilder(
      animation: state,
      builder: (ctx, _) {
        final chapters = CurriculumData.chaptersForLevel(state.currentLevel);
        return StatefulBuilder(
          builder: (ctx, setSheetState) => DraggableScrollableSheet(
            initialChildSize: 0.72,
            minChildSize: 0.45,
            maxChildSize: 0.9,
            expand: false,
            builder: (_, scrollCtrl) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Text(
                    state.t('Pick a chapter', 'Pilih bab'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${state.completedChaptersCount(chapters)} / ${chapters.length} ${state.t('chapters', 'bab')}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(ctx)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            if (lockedWarning != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: RameenColors.amberLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: RameenColors.amber.withValues(alpha: 0.65),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline_rounded,
                          size: 18, color: RameenColors.primaryDark),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          lockedWarning!,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: RameenColors.inkDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: ListView.separated(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: chapters.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, idx) {
                  final ch = chapters[idx];
                  final isCurrent = idx == state.currentChapterIndex;
                  final completedSteps = state.completedLessonsInChapter(
                    ch.id,
                    maxLessons: ch.totalLessons,
                  );
                  final isCompleted = completedSteps >= ch.totalLessons;
                  final unlocked = state.isChapterUnlocked(chapters, idx);
                  return Opacity(
                    opacity: unlocked ? 1.0 : 0.58,
                    child: InkWell(
                      onTap: () {
                        if (!unlocked) {
                          final prev = idx > 0 ? chapters[idx - 1] : ch;
                          final prevDone = state.completedLessonsInChapter(
                            prev.id,
                            maxLessons: prev.totalLessons,
                          );
                          setSheetState(() {
                            lockedWarning = state.t(
                              'Complete "${prev.title}" ($prevDone/${prev.totalLessons}) first to unlock "${ch.title}".',
                              'Selesaikan "${prev.title}" ($prevDone/${prev.totalLessons}) terlebih dahulu untuk membuka "${ch.title}".',
                            );
                          });
                          return;
                        }
                        if (state.setChapterIndex(idx)) {
                          Navigator.pop(ctx);
                        }
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: unlocked
                              ? Theme.of(ctx).colorScheme.surface
                              : Theme.of(ctx)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isCurrent
                                ? RameenColors.primary
                                : Theme.of(ctx).dividerColor,
                            width: isCurrent ? 2.4 : 1.3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? RameenColors.jade
                                    : unlocked
                                        ? RameenColors.primary
                                        : RameenColors.primary
                                            .withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                ch.badge,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 19,
                                  fontFamily: 'KleeOne',
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ch.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ch.subtitle,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Theme.of(ctx)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.6),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isCurrent)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 11, vertical: 5),
                                decoration: BoxDecoration(
                                  color: RameenColors.primary,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  isCompleted
                                      ? state.t('Done', 'Selesai')
                                      : state.t('Today', 'Hari ini'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                            else if (isCompleted)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: RameenColors.jadeLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.check_rounded,
                                        size: 14, color: RameenColors.jade),
                                    const SizedBox(width: 3),
                                    Text(
                                      '$completedSteps/${ch.totalLessons}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        color: RameenColors.jade,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else if (unlocked)
                              Text(
                                '$completedSteps/${ch.totalLessons}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(ctx)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.6),
                                ),
                              )
                            else
                              Icon(
                                Icons.lock_rounded,
                                size: 20,
                                color: Theme.of(ctx)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.45),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
          ),
        );
      },
    ),
  );
}

/// Rameen Pro / Plan Showcase Sheet
Future<void> showPlanShowcaseSheet(BuildContext context) {
  final state = AppStateScope.of(context);
  int selectedPlan = 0; // 0: Yearly, 1: 6m, 2: Monthly
  final prices = [
    (
      state.t('Rameen Pro · Yearly', 'Rameen Pro · Tahunan'),
      state.t('Free Open Source', 'Gratis Open Source'),
      state.t('All N5–N1 unlocked', 'Semua N5–N1 terbuka'),
    ),
    (
      state.t('Rameen Pro · 6 Months', 'Rameen Pro · 6 Bulan'),
      state.t('Free Open Source', 'Gratis Open Source'),
      state.t('All 100 mock sets', 'Semua 100 paket simulasi'),
    ),
    (
      state.t('Rameen Pro · Monthly', 'Rameen Pro · Bulanan'),
      state.t('Free Open Source', 'Gratis Open Source'),
      state.t('Unlimited AI & Radio', 'AI & Radio tanpa batas'),
    ),
  ];

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) => SingleChildScrollView(
        child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 20, 14, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [RameenColors.primary, RameenColors.amber],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded,
                        color: Colors.white, size: 22),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Rameen All-Access',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  state.t(
                    'Ask AI about any question, listen to Rameen Radio, and practice all JLPT N5–N1 mock tests completely unlocked.',
                    'Tanya AI tentang soal apa pun, dengarkan Rameen Radio, dan latih semua simulasi JLPT N5–N1 tanpa batas.',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              18,
              22,
              MediaQuery.of(ctx).padding.bottom + 20,
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      for (final item in [
                        (0, state.t('Yearly −25%', 'Tahunan −25%')),
                        (1, state.t('6 months', '6 bulan')),
                        (2, state.t('Monthly', 'Bulanan')),
                      ])
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setSheetState(() => selectedPlan = item.$1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selectedPlan == item.$1
                                    ? Theme.of(ctx).colorScheme.surface
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                item.$2,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: selectedPlan == item.$1
                                      ? RameenColors.primary
                                      : Theme.of(ctx)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.65),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: RameenColors.primary, width: 2),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prices[selectedPlan].$1,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              prices[selectedPlan].$3,
                              style: TextStyle(
                                fontSize: 13,
                                color: Theme.of(ctx)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: RameenColors.jadeLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          prices[selectedPlan].$2,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12.5,
                            color: RameenColors.jade,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RameenColors.amber,
                    foregroundColor: RameenColors.inkDark,
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(state.t(
                      'Continue Learning Free', 'Lanjut Belajar Gratis')),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    ),
  );
}
