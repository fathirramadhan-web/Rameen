import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';
import '../widgets/level_chapter_sheets.dart';
import '../widgets/rameen_brand.dart';
import 'arcade_games.dart';

class PlaygroundTab extends StatelessWidget {
  const PlaygroundTab({super.key});

  void _openRadioPlayer(BuildContext context, RadioEpisode ep) {
    final state = AppStateScope.of(context);
    state.startRadioEpisode(ep.id);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RadioPlayerScreen(episode: ep)),
    );
  }

  void _showAllEpisodes(BuildContext context) {
    final state = AppStateScope.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.78,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      state.t('Episodes', 'Semua Episode'),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                    const Spacer(),
                    Text(
                      state.currentLevel.code,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: RameenColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...CurriculumData.radioEpisodes.reversed.map(
                  (ep) => ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            RameenColors.primary,
                            RameenColors.primaryDark
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('rameen',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10)),
                          Text('RADIO',
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 8)),
                        ],
                      ),
                    ),
                    title: Text(
                      '#${ep.number} ${ep.titleJp}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    subtitle: Text(
                        '${ep.dateLabel} · ${ep.durationMin} min · ${ep.titleEn}'),
                    trailing: state.completedRadioEpisodeIds.contains(ep.id)
                        ? const Icon(Icons.check_circle_rounded,
                            color: RameenColors.jade)
                        : const Icon(Icons.play_circle_fill_rounded,
                            color: RameenColors.primary, size: 30),
                    onTap: () {
                      Navigator.pop(ctx);
                      _openRadioPlayer(context, ep);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ep = CurriculumData.radioEpisodes.firstWhere(
      (e) => e.id == state.activeRadioEpisodeId,
      orElse: () => CurriculumData.radioEpisodes.first,
    );

    return Column(
      children: [
        RameenCurvedHeader(
          title: state.t('Playground', 'Arena Main'),
          jpTag: '遊び場',
          subtitle: state.t(
            'Listen and play with Japanese',
            'Dengarkan drama radio & mainkan game bahasa Jepang',
          ),
          trailing: LevelPillButton(
            level: state.currentLevel,
            onColoredHeader: true,
            onTap: () => showLevelSelectorSheet(context),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
            children: [
              // Rameen Radio Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                RameenColors.primary,
                                RameenColors.primaryDark,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'rameen',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              Text(
                                'RADIO',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: RameenColors.crimson,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Text(
                                      '● ON AIR',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    ep.greeting,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '#${ep.number} ${ep.titleJp}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${ep.durationMin} min · ${ep.level.code} · ${ep.titleEn}',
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
                    const SizedBox(height: 16),
                    // 12-dot Drama Progress Bar
                    Row(
                      children: [
                        Text(
                          'Drama',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.65),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(12, (i) {
                              final done =
                                  i < state.completedRadioEpisodeIds.length;
                              final active =
                                  i == state.completedRadioEpisodeIds.length;
                              return Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: done
                                      ? RameenColors.primary
                                      : active
                                          ? Colors.transparent
                                          : Theme.of(context).dividerColor,
                                  border: active
                                      ? Border.all(
                                          color: RameenColors.primary, width: 2)
                                      : null,
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${state.completedRadioEpisodeIds.length}/12',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _openRadioPlayer(context, ep),
                      icon: const Icon(Icons.play_arrow_rounded,
                          size: 26, color: Colors.white),
                      label: Text(state.t('Listen', 'Dengarkan')),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _showAllEpisodes(context),
                        child: Text(
                          '${state.t('All episodes', 'Semua episode')} >',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Arcade Header
              Row(
                children: [
                  Text(
                    state.t('Arcade', 'Arkade'),
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w900),
                  ),
                  const Spacer(),
                  Text(
                    'ゲーム',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'KleeOne',
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 3 Retro Arcade Cards
              Row(
                children: [
                  Expanded(
                    child: _ArcadeCabinetCard(
                      title: 'Kana Invaders',
                      subtitle: 'Shoot the kana',
                      badge: 'あ・か',
                      accent: const Color(0xFFFF8BA7),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const KanaInvadersScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ArcadeCabinetCard(
                      title: 'Kotoba Dash',
                      subtitle: 'Run & match',
                      badge: '走る',
                      accent: RameenColors.arcadeAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const KotobaDashScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ArcadeCabinetCard(
                      title: 'Kanji Maze',
                      subtitle: 'Dodge the oni',
                      badge: '👹',
                      accent: RameenColors.arcadeMint,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const KanjiMazeScreen()),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                state.t(
                  "Missed ones go to Words you missed in Library.",
                  'Kata yang terlewat otomatis masuk ke Pustaka.',
                ),
                style: TextStyle(
                  fontSize: 12.5,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.58),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ArcadeCabinetCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final Color accent;
  final VoidCallback onTap;

  const _ArcadeCabinetCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 176,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: RameenColors.arcadeBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withValues(alpha: 0.7), width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'PLAY',
                  style: TextStyle(
                    fontFamily: 'DotGothic16',
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: RameenColors.arcadeBg,
                  ),
                ),
              ),
            ),
            Text(
              badge,
              style: TextStyle(
                fontFamily: 'DotGothic16',
                fontSize: 28,
                color: accent,
              ),
            ),
            Column(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'DotGothic16',
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 10.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Full Synced-Transcript Radio Player Screen
class RadioPlayerScreen extends StatefulWidget {
  final RadioEpisode episode;
  const RadioPlayerScreen({super.key, required this.episode});

  @override
  State<RadioPlayerScreen> createState() => _RadioPlayerScreenState();
}

class _RadioPlayerScreenState extends State<RadioPlayerScreen> {
  bool _showTranslation = true;

  String _fmt(int sec) {
    final m = (sec ~/ 60).toString();
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final lines = widget.episode.lines;
    final totalSec = lines.last.startSec + 12;
    final elapsed = state.radioElapsedSec.clamp(0, totalSec);
    int activeIdx = 0;
    for (int i = 0; i < lines.length; i++) {
      if (elapsed >= lines[i].startSec) activeIdx = i;
    }
    final activeLine = lines[activeIdx];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: state.t('Minimize radio player', 'Minimalkan pemutar radio'),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RameenWordmark(fontSize: 20, showBadgeIcon: false),
            SizedBox(width: 6),
            Text(
              'radio',
              style: TextStyle(
                color: RameenColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_circle_outline_rounded),
            tooltip: state.t('Mark episode completed', 'Tandai episode selesai'),
            onPressed: () {
              state.markRadioEpisodeCompleted(widget.episode.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Episode marked completed! +25 XP')),
              );
              state.addXp(25);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          children: [
            // Episode Header
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: RameenColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'RADIO',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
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
                              color: RameenColors.crimson,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              '● ON AIR',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('#${widget.episode.number} · ${widget.episode.level.code}'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.episode.titleJp,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Live Synced Transcript List
            Expanded(
              child: ListView.builder(
                itemCount: lines.length,
                itemBuilder: (_, idx) {
                  final line = lines[idx];
                  final isCurrent = idx == activeIdx;
                  return GestureDetector(
                    onTap: () => state.setRadioTime(line.startSec),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? Theme.of(context).colorScheme.surface
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: isCurrent
                            ? Border.all(
                                color: RameenColors.primary
                                    .withValues(alpha: 0.35),
                                width: 1.5,
                              )
                            : null,
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.speaker,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: line.speaker == 'みさき'
                                  ? RameenColors.crimson
                                  : RameenColors.indigo,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            state.showFurigana ? line.furigana : line.japanese,
                            style: TextStyle(
                              fontSize: isCurrent ? 19 : 16,
                              height: 1.5,
                              fontWeight: isCurrent
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isCurrent
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.42),
                            ),
                          ),
                          if (_showTranslation && isCurrent) ...[
                            const SizedBox(height: 8),
                            Text(
                              line.translation,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Chapter indicator + Progress Slider
            Row(
              children: [
                Text(
                  activeLine.chapterTitle,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(width: 8),
                Text(
                  activeLine.chapterEn,
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
                ),
                const Spacer(),
                Text(
                  '${activeIdx + 1}/${lines.length}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            Slider(
              value: elapsed.toDouble(),
              min: 0,
              max: totalSec.toDouble(),
              activeColor: RameenColors.primary,
              onChanged: (v) => state.setRadioTime(v.round()),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_fmt(elapsed), style: const TextStyle(fontSize: 12.5)),
                Text('-${_fmt((totalSec - elapsed).clamp(0, totalSec))}',
                    style: const TextStyle(fontSize: 12.5)),
              ],
            ),
            const SizedBox(height: 8),

            // Transport Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  tooltip: state.t('Rewind 10 seconds', 'Mundur 10 detik'),
                  iconSize: 34,
                  onPressed: () => state.seekRadio(-10, totalSec),
                  icon: const Icon(Icons.replay_10_rounded),
                ),
                Semantics(
                  button: true,
                  label: state.isRadioPlaying
                      ? state.t('Pause radio', 'Jeda radio')
                      : state.t('Play radio', 'Putar radio'),
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: state.toggleRadioPlayPause,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: RameenColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        state.isRadioPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: state.t('Forward 10 seconds', 'Maju 10 detik'),
                  iconSize: 34,
                  onPressed: () => state.seekRadio(10, totalSec),
                  icon: const Icon(Icons.forward_10_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Bottom utility bar (Speed, Translation, Chapters, Sleep)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                TextButton(
                  onPressed: state.cycleRadioSpeed,
                  child: Text(
                    '${state.radioSpeed}×',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: state.t(
                      'Toggle translation', 'Tampilkan/sembunyikan terjemahan'),
                  style: IconButton.styleFrom(
                    backgroundColor: _showTranslation
                        ? RameenColors.primaryLight
                        : Colors.transparent,
                  ),
                  onPressed: () =>
                      setState(() => _showTranslation = !_showTranslation),
                  icon: Icon(
                    Icons.subtitles_rounded,
                    color: _showTranslation ? RameenColors.primary : null,
                  ),
                ),
                IconButton(
                  tooltip: state.t(
                      'Toggle furigana', 'Tampilkan/sembunyikan furigana'),
                  onPressed: () => state.setFurigana(!state.showFurigana),
                  icon: Text(
                    'あ',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: state.showFurigana ? RameenColors.primary : null,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: state.t('Sleep timer', 'Pengatur waktu tidur'),
                  onPressed: () {
                    final next = state.radioSleepMinutes == null ? 15 : null;
                    state.setRadioSleep(next);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(next == null
                            ? 'Sleep timer off'
                            : 'Sleep timer set: 15 min'),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.bedtime_outlined,
                    color: state.radioSleepMinutes != null
                        ? RameenColors.primary
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Persistent Floating Mini Radio Player Bar displayed above the Bottom Navigation Bar
class FloatingMiniRadioBar extends StatelessWidget {
  const FloatingMiniRadioBar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    if (state.activeRadioEpisodeId == null) return const SizedBox.shrink();
    final ep = CurriculumData.radioEpisodes.firstWhere(
      (e) => e.id == state.activeRadioEpisodeId,
      orElse: () => CurriculumData.radioEpisodes.first,
    );

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RadioPlayerScreen(episode: ep)),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: RameenColors.primary.withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: RameenColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Text(
                'RADIO',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: RameenColors.crimson,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          '● ON AIR',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        ep.lines.first.chapterTitle,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ],
                  ),
                  Text(
                    '#${ep.number} ${ep.titleJp}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: state.isRadioPlaying
                  ? state.t('Pause radio', 'Jeda radio')
                  : state.t('Play radio', 'Putar radio'),
              onPressed: state.toggleRadioPlayPause,
              icon: Icon(
                state.isRadioPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                size: 28,
              ),
            ),
            IconButton(
              tooltip: state.t('Stop radio', 'Hentikan radio'),
              onPressed: state.stopRadio,
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
