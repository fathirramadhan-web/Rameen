import 'dart:async';
import 'package:flutter/material.dart';
import '../core/rust_bridge.dart';
import '../data/curriculum_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';
import '../widgets/level_chapter_sheets.dart';
import '../widgets/rameen_brand.dart';

class MockTestTab extends StatelessWidget {
  const MockTestTab({super.key});

  List<MockQuestion> _questionsForLevel(JlptLevel level) {
    final levelQs = CurriculumData.mockQuestions
        .where((q) => q.level == level)
        .toList();
    return levelQs.length >= 4
        ? levelQs
        : CurriculumData.mockQuestions.take(10).toList();
  }

  void _launchMock(BuildContext context, {required String mode, required int minutes}) {
    final state = AppStateScope.of(context);
    final questions = _questionsForLevel(state.currentLevel);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MockExamScreen(
          level: state.currentLevel,
          modeLabel: mode,
          timeLimitMinutes: minutes,
          questions: questions,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final takenCount = state.mockHistory
        .where((r) => r.level == state.currentLevel)
        .length;
    final questionCount = _questionsForLevel(state.currentLevel).length;

    return Column(
      children: [
        RameenCurvedHeader(
          title: state.t('Mock Test', 'Simulasi JLPT'),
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
              // Free Access Banner
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: RameenColors.amber,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Free All-Access',
                        style: TextStyle(
                          color: RameenColors.inkDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      state.t(
                        'All 100 JLPT mock sets are open with official 180-point scaled grading.',
                        'Semua 100 paket simulasi JLPT terbuka dengan skor resmi skala 180.',
                      ),
                      style: const TextStyle(
                          fontSize: 15.5, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Try Your First Mock Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'JLPT',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const RameenMascotBadge(size: 56),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.t('Try your first mock test!',
                                    'Coba simulasi pertama Anda!'),
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.t('Experience the real JLPT format',
                                    'Rasakan format ujian JLPT asli'),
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
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: RameenColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          onPressed: () => _launchMock(
                            context,
                            mode: 'Mini mock ${state.currentLevel.code}',
                            minutes: 10,
                          ),
                          child: Text(state.t('Start Test', 'Mulai')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // UP NEXT Card (Set 1 + 20-dot tracker + Exam / Practice / Mini Mock)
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
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'UP NEXT',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'JLPT ${state.currentLevel.code} · Set ${takenCount + 1}',
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.t(
                                  '$questionCount questions per set',
                                  '$questionCount soal per paket',
                                ),
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.62),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: RameenColors.crimson,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.description_outlined,
                              color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // 20-dot set tracker
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(20, (i) {
                        final done = i < takenCount;
                        final next = i == takenCount;
                        return Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done
                                ? RameenColors.primary
                                : next
                                    ? RameenColors.primarySoft
                                    : Theme.of(context).dividerColor,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$takenCount / 20 sets taken',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _launchMock(
                        context,
                        mode: 'JLPT ${state.currentLevel.code} Exam',
                        minutes: 90,
                      ),
                      icon: const Icon(Icons.timer_outlined),
                      label: Text(state.t('Start as exam · 90 min',
                          'Mulai ujian · 90 menit')),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _launchMock(
                        context,
                        mode: 'Practice ${state.currentLevel.code}',
                        minutes: 0,
                      ),
                      icon: const Icon(Icons.schedule_outlined),
                      label: Text(state.t('Practice without a timer',
                          'Latihan tanpa timer')),
                    ),
                    const SizedBox(height: 14),
                    // Mini Mock Highlight Box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? RameenColors.primary.withValues(alpha: 0.2)
                            : RameenColors.primaryLight,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: RameenColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.timer_outlined,
                                color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.t('Mini mock · about 10 min',
                                      'Mini mock · sekitar 10 menit'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.t('Quick check of your JLPT level',
                                      'Cek cepat kesiapan level JLPT Anda'),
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
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: RameenColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => _launchMock(
                              context,
                              mode: 'Mini mock ${state.currentLevel.code}',
                              minutes: 10,
                            ),
                            child: Text(state.t('Start', 'Mulai')),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // YOUR JLPT Target Date Picker Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR JLPT',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.t('Which JLPT are you taking?',
                          'Kapan jadwal JLPT target Anda?'),
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ['Dec 6, 2026', 'Jul 4, 2027', 'Not sure yet']
                          .map((dateStr) {
                        final selected = state.targetExamDate == dateStr;
                        return ChoiceChip(
                          label: Text(dateStr),
                          selected: selected,
                          selectedColor: RameenColors.primary,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : null,
                            fontWeight: FontWeight.w700,
                          ),
                          onSelected: (_) => state.setTargetExamDate(dateStr),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              if (state.mockHistory.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  state.t('Recent Results', 'Riwayat Simulasi'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                ...state.mockHistory.take(5).map(
                      (r) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: r.passed
                                ? RameenColors.jadeLight
                                : RameenColors.crimsonLight,
                            child: Icon(
                              r.passed
                                  ? Icons.verified_rounded
                                  : Icons.trending_up_rounded,
                              color: r.passed
                                  ? RameenColors.jade
                                  : RameenColors.crimson,
                            ),
                          ),
                          title: Text('${r.mode} (${r.level.code})',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text(
                              'Score: ${r.score}/${r.total} (${(r.percent * 100).round()}%)'),
                          trailing: Text(
                            r.passed ? 'PASS' : 'RETRY',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: r.passed
                                  ? RameenColors.jade
                                  : RameenColors.crimson,
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class MockExamScreen extends StatefulWidget {
  final JlptLevel level;
  final String modeLabel;
  final int timeLimitMinutes;
  final List<MockQuestion> questions;

  const MockExamScreen({
    super.key,
    required this.level,
    required this.modeLabel,
    required this.timeLimitMinutes,
    required this.questions,
  });

  @override
  State<MockExamScreen> createState() => _MockExamScreenState();
}

class _MockExamScreenState extends State<MockExamScreen> {
  int _qIdx = 0;
  final Map<int, int> _answers = {};
  bool _showFurigana = false;
  late int _remainingSec;
  int _elapsedSec = 0;
  bool _submitted = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSec = widget.timeLimitMinutes * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _submitted) return;
      if (widget.timeLimitMinutes > 0 && _remainingSec <= 1) {
        setState(() {
          _elapsedSec += 1;
          _remainingSec = 0;
        });
        _finishExam();
        return;
      }
      setState(() {
        _elapsedSec += 1;
        if (widget.timeLimitMinutes > 0 && _remainingSec > 0) {
          _remainingSec -= 1;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fmtClock(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _finishExam() {
    if (_submitted) return;
    _submitted = true;
    _timer?.cancel();
    // Aggregate section stats and call Rust FFI JLPT scorer!
    final Map<String, List<int>> bySection = {};
    int totalCorrect = 0;
    for (int i = 0; i < widget.questions.length; i++) {
      final q = widget.questions[i];
      final ok = _answers[i] == q.correctIndex;
      if (ok) totalCorrect += 1;
      bySection.putIfAbsent(q.sectionJp, () => [0, 0]);
      if (ok) bySection[q.sectionJp]![0] += 1;
      bySection[q.sectionJp]![1] += 1;
    }

    final rustReport = RustCoreBridge.instance.scoreMockExam(
      level: widget.level.code,
      durationSec: _elapsedSec,
      sections: bySection.entries
          .map((e) => {
                'name': e.key,
                'correct': e.value[0],
                'total': e.value[1],
              })
          .toList(),
    );

    final state = AppStateScope.of(context);
    state.saveMockResult(
      MockTestResult(
        id: 'mock_${DateTime.now().millisecondsSinceEpoch}',
        level: widget.level,
        mode: widget.modeLabel,
        score: totalCorrect,
        total: widget.questions.length,
        durationSec: _elapsedSec,
        date: DateTime.now(),
      ),
      unlockStampId: 'trad_01',
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MockResultReportScreen(
          report: rustReport,
          questions: widget.questions,
          answers: _answers,
        ),
      ),
    );
  }

  Future<void> _confirmExitExam() async {
    if (_answers.isEmpty) {
      if (mounted) Navigator.pop(context);
      return;
    }
    final state = AppStateScope.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.t('Leave Mock Exam?', 'Keluar dari Simulasi?')),
        content: Text(
          state.t(
            'You have answered ${_answers.length} of ${widget.questions.length} questions. Leaving now will discard your current test progress.',
            'Kamu sudah menjawab ${_answers.length} dari ${widget.questions.length} soal. Keluar sekarang akan menghapus progres simulasi ini.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(state.t('Keep Testing', 'Lanjutkan')),
          ),
          ElevatedButton(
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

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[_qIdx];
    final picked = _answers[_qIdx];
    final progress = (_qIdx + 1) / widget.questions.length;
    const letters = ['A', 'B', 'C', 'D'];

    return PopScope(
      canPop: _answers.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExitExam();
      },
      child: Scaffold(
        body: Column(
          children: [
            RameenCurvedHeader(
              title: widget.modeLabel,
              leading: IconButton(
                tooltip: AppStateScope.of(context)
                    .t('Leave mock exam', 'Keluar dari simulasi'),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: _confirmExitExam,
              ),
            trailing: Semantics(
              button: true,
              label: AppStateScope.of(context)
                  .t('Toggle furigana', 'Tampilkan/sembunyikan furigana'),
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => setState(() => _showFurigana = !_showFurigana),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _showFurigana
                        ? Colors.white.withValues(alpha: 0.28)
                        : Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'あ',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
            bottom: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'Q${_qIdx + 1} / ${widget.questions.length} · ${_answers.length} answered',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    if (widget.timeLimitMinutes > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _fmtClock(_remainingSec),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  // JLPT Question Sheet Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          q.sectionJp,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 18,
                              height: 1.4,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            children: [
                              TextSpan(text: q.sentencePrefix),
                              TextSpan(
                                text: q.underlinedWord,
                                style: const TextStyle(
                                  decoration: TextDecoration.underline,
                                  decorationThickness: 2.2,
                                  decorationColor: RameenColors.primary,
                                  color: RameenColors.primary,
                                ),
                              ),
                              TextSpan(text: q.sentenceSuffix),
                            ],
                          ),
                        ),
                        if (_showFurigana) ...[
                          const SizedBox(height: 5),
                          Text(
                            q.furiganaSentence,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.58),
                            ),
                          ),
                        ],
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(height: 1),
                        ),
                        Text(
                          q.instructionJp,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // A / B / C / D Options
                  ...q.options.asMap().entries.map((e) {
                    final sel = picked == e.key;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: InkWell(
                        onTap: () => setState(() => _answers[_qIdx] = e.key),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: sel
                                ? RameenColors.primaryLight
                                : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: sel
                                  ? RameenColors.primary
                                  : Theme.of(context).dividerColor,
                              width: sel ? 2 : 1.3,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: sel
                                      ? RameenColors.primary
                                      : Theme.of(context)
                                          .scaffoldBackgroundColor,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                    color: sel
                                        ? RameenColors.primary
                                        : Theme.of(context).dividerColor,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  letters[e.key],
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: sel ? Colors.white : null,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  e.value,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: sel ? RameenColors.inkDark : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // Bottom Navigation Bar (Prev / Next / Finish)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
              child: Row(
                children: [
                  if (_qIdx > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _qIdx -= 1),
                        child: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _qIdx + 1 < widget.questions.length
                          ? () => setState(() => _qIdx += 1)
                          : _finishExam,
                      child: Text(
                        _qIdx + 1 < widget.questions.length
                            ? 'Next Question'
                            : 'Submit & Grade',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class MockResultReportScreen extends StatelessWidget {
  final Map<String, dynamic> report;
  final List<MockQuestion> questions;
  final Map<int, int> answers;

  const MockResultReportScreen({
    super.key,
    required this.report,
    required this.questions,
    required this.answers,
  });

  @override
  Widget build(BuildContext context) {
    final passed = report['passed'] == true;
    final scaled = (report['scaled_score'] as num?)?.toInt() ?? 0;
    final threshold = (report['pass_threshold'] as num?)?.toInt() ?? 80;
    final grade = (report['grade_badge'] as String?) ?? '';
    final advice = (report['advice'] as String?) ?? '';
    final sections = (report['sections'] as List?) ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('JLPT Score Report')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: passed
                    ? [RameenColors.jade, const Color(0xFF1D6240)]
                    : [RameenColors.primary, RameenColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Text(
                  passed ? '🎉 PASSED' : 'KEEP CLIMBING',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$scaled / 180',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '$grade · Pass threshold $threshold/180',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Section Breakdown',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 10),
                  ...sections.map((s) {
                    final m = s as Map<String, dynamic>;
                    final acc = (m['accuracy_percent'] as num?)?.toInt() ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${m['name']}'),
                              Text('${m['correct']}/${m['total']} ($acc%)',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: acc / 100.0,
                            color: RameenColors.primary,
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                  Text(advice, style: const TextStyle(fontSize: 13.5)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Answer Review',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          ...questions.asMap().entries.map((e) {
            final q = e.value;
            final userAns = answers[e.key];
            final ok = userAns == q.correctIndex;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: ok ? RameenColors.jade : RameenColors.crimson,
                ),
                title: Text(
                  '${q.sentencePrefix}${q.underlinedWord}${q.sentenceSuffix}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Answer: ${q.options[q.correctIndex]}\n${q.explanation}',
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}
