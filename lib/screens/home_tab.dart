import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';
import '../widgets/level_chapter_sheets.dart';
import '../widgets/rameen_brand.dart';
import 'drill_screen.dart';

class HomeTab extends StatefulWidget {
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenStamps;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenMockTest;

  const HomeTab({
    super.key,
    required this.onOpenProfile,
    required this.onOpenStamps,
    required this.onOpenSettings,
    required this.onOpenMockTest,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _showStreakTooltip = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final chapters = CurriculumData.chaptersForLevel(state.currentLevel);
    final rawIdx = state.currentChapterIndex.clamp(0, chapters.length - 1);
    final safeIdx = state.isChapterUnlocked(chapters, rawIdx)
        ? rawIdx
        : state.highestUnlockedChapterIndex(chapters);
    final chapter = chapters[safeIdx];
    final completedInChapter = state.completedLessonsInChapter(
      chapter.id,
      maxLessons: chapter.totalLessons,
    );
    final isChapterDone = completedInChapter >= chapter.totalLessons;
    final hasNextChapter = safeIdx + 1 < chapters.length;
    final nextStep = (completedInChapter + 1).clamp(1, chapter.totalLessons);
    final currentDay = (state.completedLessonIds.length + 1).clamp(1, 32);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Top Brand Bar
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 14, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    const RameenWordmark(fontSize: 24),
                    const Spacer(),
                    LevelPillButton(
                      level: state.currentLevel,
                      onTap: () => showLevelSelectorSheet(
                        context,
                        onStartSkipTest: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DrillScreen(
                              chapter: chapters.first,
                              isSkipTest: true,
                              skipBothKana: true,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Semantics(
                      button: true,
                      label: state.t('Open profile', 'Buka profil'),
                      excludeSemantics: true,
                      child: GestureDetector(
                        onTap: widget.onOpenProfile,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: RameenColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child:
                              PixelAvatarWidget(config: state.avatar, size: 32),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: state.t('Settings', 'Pengaturan'),
                      onPressed: widget.onOpenSettings,
                      icon: Icon(
                        Icons.settings_outlined,
                        color: isDark
                            ? RameenColors.inkLightMuted
                            : RameenColors.inkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () => showPlanShowcaseSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark
                          ? RameenColors.primary.withValues(alpha: 0.22)
                          : RameenColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      state.t(
                        'All levels open · ${state.totalXp} XP climbed',
                        'Semua level terbuka · ${state.totalXp} XP terkumpul',
                      ),
                      style: const TextStyle(
                        color: RameenColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Interactive Sunset Mountain Climb Canvas
        Expanded(
          child: Stack(
            children: [
              // Painted Sunset Sky + Mt. Fuji Silhouette + Winding Trail
              Positioned.fill(
                child: CustomPaint(
                  painter: _MountainClimbPainter(
                    isDark: isDark,
                    completedSteps: completedInChapter,
                  ),
                ),
              ),

              // Scrollable Foreground Climb Path + Speech Bubble Card
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                child: Column(
                  children: [
                    // Chapter Bar + Streak & Stamp Floating Buttons
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => showChapterPickerSheet(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 13),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    RameenColors.primary,
                                    RameenColors.primaryDark,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  width: 2.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: RameenColors.primaryDark
                                        .withValues(alpha: 0.28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    chapter.chapterTag,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      chapter.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    '$completedInChapter / ${chapter.totalLessons}',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.format_list_bulleted_rounded,
                                      color: Colors.white, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          children: [
                            _FloatingMapCircle(
                              icon: Icons.local_fire_department_rounded,
                              iconColor: state.streakDays > 0
                                  ? RameenColors.primary
                                  : RameenColors.inkMuted,
                              badge: '${state.streakDays}',
                              semanticLabel: state.t(
                                'Streak ${state.streakDays} days',
                                'Streak ${state.streakDays} hari',
                              ),
                              onTap: () => setState(
                                  () => _showStreakTooltip = !_showStreakTooltip),
                            ),
                            const SizedBox(height: 10),
                            _FloatingMapCircle(
                              icon: Icons.approval_rounded,
                              iconColor: RameenColors.amber,
                              badge: '${state.unlockedStampIds.length}',
                              semanticLabel: state.t(
                                'Stamps ${state.unlockedStampIds.length}',
                                'Stempel ${state.unlockedStampIds.length}',
                              ),
                              onTap: widget.onOpenStamps,
                            ),
                          ],
                        ),
                      ],
                    ),

                    if (_showStreakTooltip) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: RameenColors.inkDark,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            state.t(
                              '🔥 ${state.streakDays}-day streak! Complete a drill today.',
                              '🔥 Streak ${state.streakDays} hari! Selesaikan latihan hari ini.',
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Speech Bubble Daily Lesson Card
                    _DailyLessonBubbleCard(
                      dayNumber: currentDay,
                      chapter: chapter,
                      completedCount: completedInChapter,
                      isChapterDone: isChapterDone,
                      nextChapterTitle:
                          hasNextChapter ? chapters[safeIdx + 1].title : null,
                      onStartDrill: () {
                        if (isChapterDone && hasNextChapter) {
                          state.setChapterIndex(safeIdx + 1);
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DrillScreen(
                              chapter: chapter,
                              stepIndex: nextStep,
                            ),
                          ),
                        );
                      },
                      onOpenMock: widget.onOpenMockTest,
                    ),

                    const SizedBox(height: 12),

                    // Climber Avatar Standing on Active Stepping Stone + Upcoming Nodes
                    _ClimbPathNodes(
                      avatar: state.avatar,
                      chapter: chapter,
                      completedCount: completedInChapter,
                      onTapStep: (stepNumber) => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DrillScreen(
                            chapter: chapter,
                            stepIndex: stepNumber,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FloatingMapCircle extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String badge;
  final String semanticLabel;
  final VoidCallback onTap;

  const _FloatingMapCircle({
    required this.icon,
    required this.iconColor,
    required this.badge,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: RameenColors.inkDark,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _DailyLessonBubbleCard extends StatelessWidget {
  final int dayNumber;
  final StudyChapter chapter;
  final int completedCount;
  final bool isChapterDone;
  final String? nextChapterTitle;
  final VoidCallback onStartDrill;
  final VoidCallback onOpenMock;

  const _DailyLessonBubbleCard({
    required this.dayNumber,
    required this.chapter,
    required this.completedCount,
    required this.isChapterDone,
    this.nextChapterTitle,
    required this.onStartDrill,
    required this.onOpenMock,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: RameenColors.primary.withValues(alpha: 0.35),
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [RameenColors.primary, RameenColors.primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      chapter.badge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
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
                          'DAY $dayNumber / 24 · ${chapter.chapterTag} · TODAY',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          chapter.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? RameenColors.surfaceDarkElevated
                                : RameenColors.surfaceWarm,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            chapter.previewTokens.join('  '),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'KleeOne',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onStartDrill,
                child: Text(
                  isChapterDone && nextChapterTitle != null
                      ? state.t('Next: $nextChapterTitle', 'Lanjut: $nextChapterTitle')
                      : completedCount > 0
                          ? state.t(
                              'Continue · Step ${completedCount + 1}/${chapter.totalLessons}',
                              'Lanjut · Langkah ${completedCount + 1}/${chapter.totalLessons}',
                            )
                          : state.t('Start Today\'s Drill', 'Mulai Latihan Hari Ini'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onOpenMock,
                icon: const Icon(Icons.assignment_outlined,
                    size: 17, color: RameenColors.primary),
                label: Text(
                  state.t('Or take a free JLPT mini mock test', 'Atau coba mini mock test JLPT gratis'),
                  style: const TextStyle(
                    color: RameenColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Speech bubble downward tail aligned toward climber
        Align(
          alignment: const Alignment(0.45, 0),
          child: CustomPaint(
            size: const Size(24, 14),
            painter: _BubbleTailPainter(
              color: Theme.of(context).colorScheme.surface,
              borderColor: RameenColors.primary.withValues(alpha: 0.35),
            ),
          ),
        ),
      ],
    );
  }
}

class _ClimbPathNodes extends StatelessWidget {
  final AvatarConfig avatar;
  final StudyChapter chapter;
  final int completedCount;
  final void Function(int stepNumber) onTapStep;

  const _ClimbPathNodes({
    required this.avatar,
    required this.chapter,
    required this.completedCount,
    required this.onTapStep,
  });

  @override
  Widget build(BuildContext context) {
    final activeStep = completedCount >= 4 ? 4 : completedCount + 1;
    final steps = [
      (step: 1, offsetX: 0.42, label: 'Step 1 · ${chapter.title}'),
      (step: 2, offsetX: -0.35, label: 'Step 2 · Listening & Audio'),
      (step: 3, offsetX: 0.25, label: 'Step 3 · Speed Review'),
      (step: 4, offsetX: -0.22, label: 'Summit Check · Stamp'),
    ];

    return Column(
      children: steps.map((s) {
        final done = s.step <= completedCount;
        final active = s.step == activeStep;
        final locked = s.step > activeStep;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Align(
            alignment: Alignment(s.offsetX, 0),
            child: GestureDetector(
              onTap: locked ? null : () => onTapStep(s.step),
              child: Column(
                children: [
                  if (active)
                    Stack(
                      alignment: Alignment.bottomCenter,
                      clipBehavior: Clip.none,
                      children: [
                        // Stepping Stone Ring
                        Container(
                          width: 112,
                          height: 62,
                          decoration: BoxDecoration(
                            color: done ? RameenColors.jade : RameenColors.primary,
                            borderRadius: BorderRadius.circular(56),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.8),
                              width: 4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (done
                                        ? RameenColors.jade
                                        : RameenColors.primaryDark)
                                    .withValues(alpha: 0.45),
                                blurRadius: 0,
                                offset: const Offset(0, 7),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                                done ? Icons.check_rounded : Icons.star_rounded,
                                color: Colors.white,
                                size: 30),
                          ),
                        ),
                        // Full-body Pixel Avatar standing on stepping stone!
                        Positioned(
                          bottom: 24,
                          child: PixelAvatarWidget(
                            config: avatar,
                            size: 62,
                            fullBody: true,
                          ),
                        ),
                      ],
                    )
                  else
                    Container(
                      width: 82,
                      height: 48,
                      decoration: BoxDecoration(
                        color: locked
                            ? Colors.grey.shade400
                            : done
                                ? RameenColors.jade
                                : RameenColors.amber,
                        borderRadius: BorderRadius.circular(42),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.7),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.16),
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Icon(
                        locked ? Icons.lock_rounded : Icons.check_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surface
                          .withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      s.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: locked
                            ? Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.45)
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  final Color color;
  final Color borderColor;
  _BubbleTailPainter({required this.color, required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    final border = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0);
    canvas.drawPath(
      border,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MountainClimbPainter extends CustomPainter {
  final bool isDark;
  final int completedSteps;
  _MountainClimbPainter({required this.isDark, required this.completedSteps});

  @override
  void paint(Canvas canvas, Size size) {
    // Sunset Sky Gradient
    final skyRect = Rect.fromLTWH(0, 0, size.width, size.height * 0.42);
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? [const Color(0xFF3E1C14), const Color(0xFF281915)]
            : [RameenColors.skySunsetTop, RameenColors.skySunsetMid],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // Distant warm sun orb
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.14),
      38,
      Paint()..color = Colors.white.withValues(alpha: isDark ? 0.12 : 0.35),
    );

    // Mt. Fuji Silhouette in center-back
    final fuji = Path()
      ..moveTo(size.width * 0.12, size.height * 0.42)
      ..quadraticBezierTo(
          size.width * 0.38, size.height * 0.32, size.width * 0.45, size.height * 0.18)
      ..lineTo(size.width * 0.55, size.height * 0.18)
      ..quadraticBezierTo(
          size.width * 0.62, size.height * 0.32, size.width * 0.88, size.height * 0.42)
      ..close();
    canvas.drawPath(
      fuji,
      Paint()
        ..color = isDark
            ? const Color(0xFF4A2A20)
            : const Color(0xFFD68C6B).withValues(alpha: 0.7),
    );

    // Rolling warm foreground meadow
    final hillRect = Rect.fromLTWH(0, size.height * 0.34, size.width, size.height * 0.66);
    final hillPath = Path()
      ..moveTo(0, size.height * 0.38)
      ..quadraticBezierTo(
          size.width * 0.5, size.height * 0.31, size.width, size.height * 0.38)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      hillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [const Color(0xFF241E1B), const Color(0xFF171311)]
              : [RameenColors.hillNear, const Color(0xFFEBD2B8)],
        ).createShader(hillRect),
    );

    // Winding climbing trail ribbon
    final trail = Path()
      ..moveTo(size.width * 0.70, size.height * 0.52)
      ..cubicTo(
        size.width * 0.15,
        size.height * 0.62,
        size.width * 0.82,
        size.height * 0.76,
        size.width * 0.36,
        size.height * 0.96,
      );
    canvas.drawPath(
      trail,
      Paint()
        ..color = (isDark ? RameenColors.primaryDark : RameenColors.primary)
            .withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round,
    );

    // Soft clouds
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: isDark ? 0.08 : 0.45);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(size.width * 0.22, size.height * 0.22),
            width: 84,
            height: 28),
        cloudPaint);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(size.width * 0.18, size.height * 0.68),
            width: 68,
            height: 24),
        cloudPaint);
  }

  @override
  bool shouldRepaint(covariant _MountainClimbPainter old) =>
      old.isDark != isDark || old.completedSteps != completedSteps;
}
