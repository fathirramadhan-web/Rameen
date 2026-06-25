import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../core/rust_bridge.dart';
import '../data/curriculum_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';

class DrillScreen extends StatefulWidget {
  final StudyChapter chapter;
  final int stepIndex;
  final bool isSkipTest;
  final bool skipBothKana;

  const DrillScreen({
    super.key,
    required this.chapter,
    this.stepIndex = 1,
    this.isSkipTest = false,
    this.skipBothKana = false,
  });

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> {
  bool _started = false;
  late List<DrillQuestion> _questions;
  int _qIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  int _correctCount = 0;
  int _sessionXp = 0;
  final List<String> _correctVocabIds = [];
  final List<String> _wrongVocabIds = [];
  final List<bool?> _progressTrack = [];
  String? _heardKanaToast;
  Timer? _questionTimer;
  int _remainingSec = 0;

  @override
  void initState() {
    super.initState();
    _questions = _buildQuestions();
    _progressTrack.addAll(List<bool?>.filled(_questions.length, null));
    if (widget.isSkipTest) {
      _started = true;
    }
  }

  @override
  void dispose() {
    _questionTimer?.cancel();
    super.dispose();
  }

  List<String> _activeKanaRowsForStep() {
    switch (widget.stepIndex) {
      case 1:
        return const ['a', 'ka'];
      case 2:
        return const ['sa', 'ta'];
      case 3:
        return const ['na', 'ha'];
      default:
        return const ['ma', 'ya', 'ra', 'wa', 'n'];
    }
  }

  List<DrillQuestion> _buildQuestions() {
    final rng = Random(widget.chapter.id.hashCode + widget.stepIndex * 31);
    if (widget.chapter.isKana || widget.isSkipTest) {
      final list = widget.chapter.isKatakana
          ? CurriculumData.katakanaList
          : CurriculumData.hiraganaList;
      final activeRows = _activeKanaRowsForStep();
      final stepPool = list.where((k) => activeRows.contains(k.row)).toList();
      final focus = widget.isSkipTest
          ? list.take(20).toList()
          : (stepPool.isNotEmpty ? stepPool : list.take(10).toList());
      final result = <DrillQuestion>[];
      final count = widget.isSkipTest ? 10 : 8;
      for (int i = 0; i < count; i++) {
        final target = focus[i % focus.length];
        final distractors = list
            .where((k) => k.romaji != target.romaji)
            .toList()
          ..shuffle(rng);
        final opts = [
          target.romaji,
          distractors[0].romaji,
          distractors[1].romaji,
          distractors[2].romaji,
        ]..shuffle(rng);
        result.add(
          DrillQuestion(
            id: 'q_$i',
            section: 'READING',
            promptLabel: 'Choose the correct reading',
            mainText: target.kana,
            subReading: RustCoreBridge.instance.kanaToRomaji(target.kana),
            options: opts,
            correctIndex: opts.indexOf(target.romaji),
            explanation: '${target.kana} is read "${target.romaji}". ${target.tip}',
          ),
        );
      }
      return result;
    }

    // Vocabulary / Kanji Drill
    final bank = CurriculumData.vocabBank
        .where((v) => v.level == widget.chapter.level)
        .toList();
    final pool = bank.length >= 6 ? bank : CurriculumData.vocabBank;
    final selected = List<VocabItem>.from(pool)..shuffle(rng);
    final items = selected.take(8).toList();
    return items.asMap().entries.map((entry) {
      final v = entry.value;
      final askReading = (entry.key + widget.stepIndex).isEven;
      final others = CurriculumData.vocabBank
          .where((o) => o.id != v.id)
          .toList()
        ..shuffle(rng);
      final opts = askReading
          ? ([v.reading, others[0].reading, others[1].reading, others[2].reading]
            ..shuffle(rng))
          : ([v.meaningEn, others[0].meaningEn, others[1].meaningEn, others[2].meaningEn]
            ..shuffle(rng));
      final answer = askReading ? v.reading : v.meaningEn;
      return DrillQuestion(
        id: 'vq_${entry.key}',
        section: askReading ? 'READING' : 'MEANING',
        promptLabel: askReading
            ? 'Select the correct reading'
            : 'Select the correct meaning',
        mainText: v.japanese,
        subReading: '${v.reading} (${v.romaji})',
        options: opts,
        correctIndex: opts.indexOf(answer),
        explanation: '${v.japanese} (${v.reading}) = ${v.meaningEn}\nEx: ${v.exampleJp}',
        vocabId: v.id,
      );
    }).toList();
  }

  void _startTimerIfNeeded() {
    _questionTimer?.cancel();
    final limit = AppStateScope.of(context).drillTimeLimitSec;
    if (limit <= 0) return;
    _remainingSec = limit;
    _questionTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _answered) {
        t.cancel();
        return;
      }
      if (_remainingSec <= 1) {
        t.cancel();
        _selectOption(-1);
      } else {
        setState(() => _remainingSec -= 1);
      }
    });
  }

  void _selectOption(int index) {
    if (_answered) return;
    _questionTimer?.cancel();
    final q = _questions[_qIndex];
    final isCorrect = index == q.correctIndex;
    setState(() {
      _selectedOption = index;
      _answered = true;
      _progressTrack[_qIndex] = isCorrect;
      if (isCorrect) {
        _correctCount += 1;
        _sessionXp += 15;
        if (q.vocabId != null) _correctVocabIds.add(q.vocabId!);
      } else {
        if (q.vocabId != null) _wrongVocabIds.add(q.vocabId!);
      }
    });
  }

  void _nextQuestion() {
    if (_qIndex + 1 >= _questions.length) {
      final state = AppStateScope.of(context);
      final acc = ((_correctCount / _questions.length) * 100).round();
      final passThreshold = widget.isSkipTest ? 75 : 60;
      final passed = acc >= passThreshold;
      final lockedStamps = CurriculumData.allStamps
          .where((s) => !state.unlockedStampIds.contains(s.id))
          .toList();
      final StampItem? newlyUnlockedStamp =
          lockedStamps.isNotEmpty ? lockedStamps.first : null;

      if (!passed) {
        state.addXp((_sessionXp ~/ 2).clamp(5, 50));
        _showFailedDialog(acc, passThreshold);
        return;
      }

      if (widget.isSkipTest) {
        final chapters = CurriculumData.chaptersForLevel(state.currentLevel);
        final toComplete = widget.skipBothKana && chapters.length >= 2
            ? [chapters[0], chapters[1]]
            : [widget.chapter];
        state.completeChapterSteps(
          chaptersToComplete: toComplete,
          earnedXp: _sessionXp,
          unlockStampId: newlyUnlockedStamp?.id,
        );
      } else {
        state.recordDrillResult(
          lessonId: state.lessonKey(widget.chapter.id, widget.stepIndex),
          earnedXp: _sessionXp,
          correctVocabIds: _correctVocabIds,
          wrongVocabIds: _wrongVocabIds,
          unlockStampId: newlyUnlockedStamp?.id,
        );
      }

      final chapters = CurriculumData.chaptersForLevel(state.currentLevel);
      final curIdx = chapters.indexWhere((c) => c.id == widget.chapter.id);
      final chapterCompleted = state.isChapterCompleted(widget.chapter);
      final targetNextIdx = (widget.isSkipTest && widget.skipBothKana)
          ? state.highestUnlockedChapterIndex(chapters)
          : (curIdx + 1);
      final nextChapter = (chapterCompleted &&
              curIdx >= 0 &&
              targetNextIdx > curIdx &&
              targetNextIdx < chapters.length)
          ? chapters[targetNextIdx]
          : null;

      _showSummaryDialog(
        newlyUnlockedStamp,
        acc: acc,
        nextChapter: nextChapter,
        nextChapterIndex: targetNextIdx,
      );
      return;
    }
    setState(() {
      _qIndex += 1;
      _selectedOption = null;
      _answered = false;
    });
    _startTimerIfNeeded();
  }

  void _showFailedDialog(int acc, int threshold) {
    final state = AppStateScope.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: RameenColors.crimsonLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.refresh_rounded,
                  color: RameenColors.crimson, size: 36),
            ),
            const SizedBox(height: 12),
            Text(
              state.t('Keep Practicing!', 'Terus Berlatih!'),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
            ),
          ],
        ),
        content: Text(
          state.t(
            'You scored $acc%. Score at least $threshold% to complete this ${widget.isSkipTest ? "skip test" : "step"}.',
            'Skor Anda $acc%. Dapatkan minimal $threshold% untuk menyelesaikan ${widget.isSkipTest ? "tes lompat ini" : "langkah ini"}.',
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text(state.t('Back', 'Kembali')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _qIndex = 0;
                _selectedOption = null;
                _answered = false;
                _correctCount = 0;
                _sessionXp = 0;
                _correctVocabIds.clear();
                _wrongVocabIds.clear();
                _questions = _buildQuestions();
                _progressTrack
                  ..clear()
                  ..addAll(List<bool?>.filled(_questions.length, null));
              });
              _startTimerIfNeeded();
            },
            child: Text(state.t('Retry', 'Coba Lagi')),
          ),
        ],
      ),
    );
  }

  void _showSummaryDialog(
    StampItem? unlockedStamp, {
    required int acc,
    StudyChapter? nextChapter,
    int? nextChapterIndex,
  }) {
    final state = AppStateScope.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: RameenColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                unlockedStamp?.icon ?? Icons.emoji_events_rounded,
                color: unlockedStamp?.tint ?? RameenColors.primary,
                size: 36,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              nextChapter != null
                  ? state.t('Chapter Complete!', 'Bab Selesai!')
                  : state.t('Step Complete!', 'Langkah Selesai!'),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Accuracy $acc% · +$_sessionXp XP',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: RameenColors.primary,
              ),
            ),
            if (nextChapter != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: RameenColors.jadeLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock_open_rounded,
                        color: RameenColors.jade, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        state.t(
                          'Next chapter unlocked: ${nextChapter.title}',
                          'Bab berikutnya terbuka: ${nextChapter.title}',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: RameenColors.jade,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (unlockedStamp != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: RameenColors.amberLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.approval_rounded,
                        color: unlockedStamp.tint, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        state.t(
                          'Stamp unlocked: ${unlockedStamp.nameEn} (${unlockedStamp.nameJp})',
                          'Stempel terbuka: ${unlockedStamp.nameEn} (${unlockedStamp.nameJp})',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: RameenColors.inkDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (nextChapter != null && nextChapterIndex != null)
            ElevatedButton(
              onPressed: () {
                state.setChapterIndex(nextChapterIndex);
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: Text(
                state.t(
                  'Continue to ${nextChapter.title}',
                  'Lanjut ke ${nextChapter.title}',
                ),
              ),
            )
          else
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: Text(state.t('Back to Climb', 'Kembali')),
            ),
        ],
      ),
    );
  }

  void _showAskAiExplain(DrillQuestion q) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: RameenColors.primary),
                SizedBox(width: 8),
                Text(
                  'Ask Rameen AI',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${q.mainText}  →  ${q.options[q.correctIndex]}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontFamily: 'KleeOne',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              q.explanation,
              style: const TextStyle(fontSize: 15, height: 1.45),
            ),
            const SizedBox(height: 12),
            Text(
              'Romaji: ${RustCoreBridge.instance.kanaToRomaji(q.mainText)}',
              style: TextStyle(
                fontSize: 12.5,
                color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      return _buildBriefing(context);
    }
    return _buildActiveQuiz(context);
  }

  Widget _buildBriefing(BuildContext context) {
    final state = AppStateScope.of(context);
    final kanaSource = widget.chapter.isKatakana
        ? CurriculumData.katakanaList
        : CurriculumData.hiraganaList;
    final activeRows = _activeKanaRowsForStep();
    final todayFive = kanaSource
        .where((k) => activeRows.contains(k.row))
        .take(5)
        .toList();
    final cols = const ['n', 'wa', 'ra', 'ya', 'ma', 'ha', 'na', 'ta', 'sa', 'ka', 'a'];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: state.t('Close drill', 'Tutup latihan'),
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.isSkipTest
              ? '${widget.chapter.title} · Skip Test'
              : '${widget.chapter.title} · Step ${widget.stepIndex}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        child: Column(
          children: [
            Text(
              state.t("Today's drill", 'Latihan hari ini'),
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 18),
            // Stats Box
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            state.t('Questions', 'Soal'),
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_questions.length}',
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                    VerticalDivider(color: Theme.of(context).dividerColor),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            state.t('Per question', 'Per soal'),
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            state.drillTimeLimitSec == 0
                                ? state.t('No limit', 'Tanpa batas')
                                : '${state.drillTimeLimitSec}s',
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Today's Letters / Preview Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: RameenColors.primary.withValues(alpha: 0.35),
                  width: 1.4,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    widget.chapter.isKana
                        ? state.t("Today's letters — tap to inspect",
                            'Huruf hari ini — ketuk untuk melihat')
                        : state.t("Today's key words", 'Kata kunci hari ini'),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (widget.chapter.isKana)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: todayFive.map((k) {
                        final isTapped = _heardKanaToast == k.kana;
                        return GestureDetector(
                          onTap: () => setState(() => _heardKanaToast = k.kana),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 56,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isTapped
                                  ? RameenColors.primary
                                  : Theme.of(context).scaffoldBackgroundColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isTapped
                                    ? RameenColors.primary
                                    : Theme.of(context).dividerColor,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  k.kana,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'KleeOne',
                                    color: isTapped ? Colors.white : null,
                                  ),
                                ),
                                Text(
                                  k.romaji,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isTapped
                                        ? Colors.white.withValues(alpha: 0.9)
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.55),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: widget.chapter.previewTokens
                          .map(
                            (tok) => Chip(
                              label: Text(
                                tok,
                                style: const TextStyle(
                                  fontFamily: 'KleeOne',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  const SizedBox(height: 12),
                  Builder(
                    builder: (_) {
                      final inspected = _heardKanaToast == null
                          ? null
                          : todayFive
                              .where((k) => k.kana == _heardKanaToast)
                              .firstOrNull;
                      final displayTip = (inspected != null && inspected.tip.isNotEmpty)
                          ? '${inspected.kana} (${inspected.romaji}) — ${inspected.tip}'
                          : widget.chapter.tipText;
                      return Text(
                        displayTip,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              inspected != null ? FontWeight.w700 : FontWeight.w400,
                          color: inspected != null
                              ? RameenColors.primary
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.72),
                        ),
                        textAlign: TextAlign.center,
                      );
                    },
                  ),
                ],
              ),
            ),

            if (widget.chapter.isKana) ...[
              const SizedBox(height: 20),
              Text(
                state.t('Your place in the kana chart (today in terracotta)',
                    'Posisi Anda di tabel kana (hari ini berwarna terracotta)'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 10),
              // Traditional Right-to-Left Gojuon Chart
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: cols.map((colKey) {
                  final chars = kanaSource.where((k) => k.row == colKey).toList();
                  final isToday = activeRows.contains(colKey);
                  return Expanded(
                    child: Column(
                      children: [
                        Text(
                          colKey,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isToday
                                ? RameenColors.primary
                                : Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(height: 4),
                        ...chars.map(
                          (k) => Container(
                            margin: const EdgeInsets.symmetric(
                                vertical: 2, horizontal: 1.5),
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isToday
                                  ? RameenColors.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              k.kana,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isToday
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: isToday
                                    ? Colors.white
                                    : Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.45),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(color: Theme.of(context).dividerColor),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: () {
                  setState(() => _started = true);
                  _startTimerIfNeeded();
                },
                child: Text(state.t('Start Drill', 'Mulai Latihan')),
              ),
              if (widget.chapter.isKana) ...[
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DrillScreen(
                          chapter: widget.chapter,
                          isSkipTest: true,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    state.t(
                      'Already know ${widget.chapter.title.toLowerCase()}? Test out of it',
                      'Sudah hafal ${widget.chapter.title.toLowerCase()}? Ikuti tes lewati',
                    ),
                    style: const TextStyle(
                      color: RameenColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmExitQuiz() async {
    if (_qIndex == 0 && !_answered) {
      Navigator.pop(context);
      return;
    }
    final state = AppStateScope.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.t('Leave drill?', 'Keluar dari latihan?')),
        content: Text(state.t(
          'Your current step progress will not be saved.',
          'Progres langkah saat ini belum akan tersimpan.',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(state.t('Keep Going', 'Lanjut')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: RameenColors.crimson,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(state.t('Leave', 'Keluar')),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      Navigator.pop(context);
    }
  }

  Widget _buildActiveQuiz(BuildContext context) {
    final q = _questions[_qIndex];
    final state = AppStateScope.of(context);

    return PopScope(
      canPop: _qIndex == 0 && !_answered,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExitQuiz();
      },
      child: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Progress Row
              Row(
                children: [
                  IconButton(
                    tooltip: state.t('Close drill', 'Tutup latihan'),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: _confirmExitQuiz,
                  ),
                  Expanded(
                    child: Row(
                      children: List.generate(_questions.length, (i) {
                        final res = _progressTrack[i];
                        final color = res == true
                            ? RameenColors.jade
                            : res == false
                                ? RameenColors.crimson
                                : i == _qIndex
                                    ? RameenColors.primary
                                    : Theme.of(context).dividerColor;
                        return Expanded(
                          child: Container(
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: RameenColors.amberLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '$_sessionXp XP',
                      style: const TextStyle(
                        color: RameenColors.inkDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    '${q.section} · Q${_qIndex + 1}/${_questions.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                      color: RameenColors.primary,
                    ),
                  ),
                  const Spacer(),
                  if (state.drillTimeLimitSec > 0 && !_answered)
                    Text(
                      '⏱ ${_remainingSec}s',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: RameenColors.crimson,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Question Display Card
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxHeight < 225;
                    final longText = q.mainText.length > 6;
                    final fontSize = longText
                        ? (compact ? 22.0 : 34.0)
                        : (compact ? 36.0 : 64.0);
                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: compact ? 8 : 20,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(26),
                        border:
                            Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: (constraints.maxHeight -
                                    (compact ? 18 : 42))
                                .clamp(0, double.infinity),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                q.promptLabel,
                                style: TextStyle(
                                  fontSize: compact ? 12 : 14,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.6),
                                ),
                              ),
                              SizedBox(height: compact ? 4 : 18),
                              Text(
                                q.mainText,
                                style: TextStyle(
                                  fontSize: fontSize,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'KleeOne',
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: compact ? 4 : 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: Size(0, compact ? 32 : 40),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14),
                                    ),
                                    onPressed: () => _showAskAiExplain(q),
                                    icon: const Icon(Icons.auto_awesome_rounded,
                                        size: 17, color: RameenColors.primary),
                                    label: const Text('Ask AI'),
                                  ),
                                  if (q.vocabId != null) ...[
                                    const SizedBox(width: 10),
                                    IconButton.outlined(
                                      tooltip: state.bookmarkedWordIds
                                              .contains(q.vocabId)
                                          ? state.t('Remove bookmark',
                                              'Hapus favorit')
                                          : state.t('Bookmark word',
                                              'Simpan favorit'),
                                      onPressed: () =>
                                          state.toggleBookmark(q.vocabId!),
                                      icon: Icon(
                                        state.bookmarkedWordIds
                                                .contains(q.vocabId)
                                            ? Icons.star_rounded
                                            : Icons.star_outline_rounded,
                                        color: RameenColors.amber,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // 2x2 Option Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.85,
                ),
                itemCount: q.options.length,
                itemBuilder: (_, idx) {
                  final isCorrect = idx == q.correctIndex;
                  final isPicked = idx == _selectedOption;
                  Color bg = Theme.of(context).colorScheme.surface;
                  Color border = Theme.of(context).dividerColor;
                  if (_answered) {
                    if (isCorrect) {
                      bg = RameenColors.jadeLight;
                      border = RameenColors.jade;
                    } else if (isPicked) {
                      bg = RameenColors.crimsonLight;
                      border = RameenColors.crimson;
                    }
                  }
                  return InkWell(
                    onTap: () => _selectOption(idx),
                    borderRadius: BorderRadius.circular(18),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: border,
                          width: (_answered && (isCorrect || isPicked)) ? 2.2 : 1.4,
                        ),
                      ),
                      child: Text(
                        q.options[idx],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: (_answered && (isCorrect || isPicked))
                              ? RameenColors.inkDark
                              : null,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                },
              ),

              if (_answered) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _selectedOption == q.correctIndex
                        ? RameenColors.jadeLight
                        : RameenColors.crimsonLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedOption == q.correctIndex
                            ? '✓ Correct! +15 XP'
                            : '✗ Not quite — Answer: ${q.options[q.correctIndex]}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: _selectedOption == q.correctIndex
                              ? RameenColors.jade
                              : RameenColors.crimson,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        q.explanation,
                        style: const TextStyle(
                            fontSize: 13, color: RameenColors.inkDark),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _nextQuestion,
                  child: Text(
                    _qIndex + 1 >= _questions.length
                        ? 'Finish Drill'
                        : 'Continue',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}
