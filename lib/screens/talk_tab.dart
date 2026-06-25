import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/rust_bridge.dart';
import '../data/curriculum_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';
import '../widgets/level_chapter_sheets.dart';
import '../widgets/rameen_brand.dart';

class TalkTab extends StatefulWidget {
  const TalkTab({super.key});

  @override
  State<TalkTab> createState() => _TalkTabState();
}

class _TalkTabState extends State<TalkTab> {
  int _selectedScenarioIdx = 0;

  void _showConsentAndStart(TalkScenario scenario) {
    final state = AppStateScope.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.t('Before you talk with Rameen', 'Sebelum berbicara dengan Rameen'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              state.t(
                'Choose how your conversation is evaluated:',
                'Bagaimana percakapan Anda dievaluasi:',
              ),
              style: TextStyle(
                color: Theme.of(ctx)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.65),
              ),
            ),
            const SizedBox(height: 16),
            _InfoBullet(
              icon: Icons.memory_rounded,
              text: state.t(
                'On-device evaluation checks politeness, particles, and converts Romaji to Kana locally.',
                'Evaluasi di perangkat memeriksa kesopanan, partikel, dan mengubah Romaji ke Kana secara lokal.',
              ),
            ),
            const SizedBox(height: 12),
            _InfoBullet(
              icon: Icons.auto_awesome_rounded,
              text: state.geminiApiKey.isNotEmpty
                  ? state.t(
                      'Gemini API key detected — live AI tutor responses are enabled!',
                      'Kunci API Gemini terdeteksi — respons tutor AI langsung aktif!',
                    )
                  : state.t(
                      'Optional: Add a Gemini API key in Settings anytime for live cloud AI replies.',
                      'Opsional: Tambahkan kunci API Gemini di Pengaturan kapan saja untuk balasan AI cloud.',
                    ),
            ),
            const SizedBox(height: 12),
            _InfoBullet(
              icon: Icons.history_rounded,
              text: state.t(
                'Conversation goals track automatically as you practice.',
                'Target percakapan dilacak otomatis saat Anda berlatih.',
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TalkChatScreen(scenario: scenario),
                  ),
                );
              },
              child: Text(state.t('Agree and start', 'Setuju dan mulai')),
            ),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(state.t('Not now', 'Nanti saja')),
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
    final state = AppStateScope.of(context);
    final scenario = CurriculumData.talkScenarios[_selectedScenarioIdx];
    final todayWords = state.learnedWordIds
        .take(5)
        .map(CurriculumData.vocabById)
        .whereType<VocabItem>()
        .toList();

    return Column(
      children: [
        RameenCurvedHeader(
          title: state.t('Talk', 'Bicara'),
          subtitle: state.t("Today's conversation", 'Percakapan hari ini'),
          trailing: LevelPillButton(
            level: state.currentLevel,
            onColoredHeader: true,
            onTap: () => showLevelSelectorSheet(context),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
            child: Column(
              children: [
                // Scenario Main Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tutor Greeting Bubble
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const RameenMascotBadge(size: 56),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Theme.of(context).scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'rameen',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: RameenColors.primary,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'ゆっくり話します。まちがえても だいじょうぶ！',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        state.t("TODAY'S TOPIC", 'TOPIK HARI INI'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scenario.titleEn,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        scenario.titleJp,
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'KleeOne',
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.62),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _RoleRow(
                          label: state.t('Your role', 'Peran Anda'),
                          value: scenario.yourRole),
                      const SizedBox(height: 4),
                      _RoleRow(
                          label: state.t("Tutor's role", 'Peran Tutor'),
                          value: scenario.tutorRole),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(),
                      ),
                      Text(
                        state.t('GOALS', 'TARGET'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...scenario.goals.asMap().entries.map(
                            (e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: const BoxDecoration(
                                      color: RameenColors.primaryLight,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${e.key + 1}',
                                      style: const TextStyle(
                                        color: RameenColors.primary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      e.value,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(),
                      ),
                      Text(
                        state.t("TODAY'S WORDS", 'KATA HARI INI'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (todayWords.isEmpty)
                        Text(
                          state.t(
                            'Once you finish a drill on Home, the words you learned will show up here.',
                            'Setelah menyelesaikan latihan di Beranda, kata yang dipelajari akan tampil di sini.',
                          ),
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: todayWords
                              .map((w) => Chip(label: Text('${w.japanese} (${w.reading})')))
                              .toList(),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                Text(
                  state.t('Change topic', 'Ganti topik'),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: CurriculumData.talkScenarios
                        .asMap()
                        .entries
                        .map((e) {
                      final active = e.key == _selectedScenarioIdx;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(e.value.titleEn),
                          selected: active,
                          selectedColor: RameenColors.primary,
                          labelStyle: TextStyle(
                            color: active ? Colors.white : null,
                            fontWeight: FontWeight.w700,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedScenarioIdx = e.key),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Bottom Pinned Start Button (clears floating Mini Radio Bar when active)
        Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            8,
            18,
            state.activeRadioEpisodeId != null ? 98 : 14,
          ),
          child: ElevatedButton(
            onPressed: () => _showConsentAndStart(scenario),
            child: Text(state.t('Start conversation', 'Mulai percakapan')),
          ),
        ),
      ],
    );
  }
}

class _RoleRow extends StatelessWidget {
  final String label;
  final String value;
  const _RoleRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.58),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _InfoBullet extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoBullet({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: RameenColors.primary, size: 22),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4))),
      ],
    );
  }
}

class TalkChatScreen extends StatefulWidget {
  final TalkScenario scenario;
  const TalkChatScreen({super.key, required this.scenario});

  @override
  State<TalkChatScreen> createState() => _TalkChatScreenState();
}

class _TalkChatScreenState extends State<TalkChatScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late List<TalkMessage> _messages;
  final Set<int> _completedGoals = {};
  bool _feedbackMode = true;
  bool _sending = false;
  int _turn = 0;

  @override
  void initState() {
    super.initState();
    _messages = [
      TalkMessage(
        isUser: false,
        japanese: widget.scenario.openingMsgJp,
        translation: widget.scenario.openingMsgEn,
      ),
    ];
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _sending) return;
    _ctrl.clear();

    final state = AppStateScope.of(context);
    setState(() => _sending = true);

    // Always run Rust FFI evaluation for instant Romaji normalization & scoring
    final rustEval = RustCoreBridge.instance.evaluateTalkTurn(
      userText: text,
      scenarioId: widget.scenario.id,
      turnIndex: _turn,
      level: state.currentLevel.code,
    );

    final normalizedJp = (rustEval['normalized_japanese'] as String?) ?? text;
    final accScore = (rustEval['accuracy_score'] as num?)?.toInt() ?? 85;
    String feedback = (rustEval['feedback'] as String?) ?? '';
    String tutorJp = (rustEval['tutor_reply_jp'] as String?) ??
        widget.scenario.sampleTutorReplies[_turn % widget.scenario.sampleTutorReplies.length];
    String tutorEn = (rustEval['tutor_reply_en'] as String?) ??
        'Great! Keep practicing Japanese.';
    final goalIdx = rustEval['completed_goal_index'] as int?;

    // If user entered a Gemini API key in Settings, upgrade tutor reply via Gemini API!
    if (state.geminiApiKey.isNotEmpty) {
      try {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${state.geminiApiKey}',
        );
        final res = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {
                    'text':
                        'You are a friendly JLPT ${state.currentLevel.code} Japanese tutor roleplaying "${widget.scenario.titleEn}" (${widget.scenario.tutorRole}). Reply in 1-2 short natural Japanese sentences, then on a new line write EN: followed by the English translation. User said: $normalizedJp'
                  }
                ]
              }
            ],
          }),
        );
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final replyText = (data['candidates']?[0]?['content']?['parts']?[0]
                  ?['text'] as String?) ??
              '';
          if (replyText.isNotEmpty) {
            final parts = replyText.split('EN:');
            tutorJp = parts.first.trim();
            if (parts.length > 1) tutorEn = parts[1].trim();
          }
        }
      } catch (_) {
        // Gracefully keep Rust offline reply
      }
    }

    if (!mounted) return;
    setState(() {
      _messages.add(
        TalkMessage(
          isUser: true,
          japanese: normalizedJp,
          translation: text == normalizedJp ? '' : 'Input: $text',
          feedback: _feedbackMode ? feedback : null,
          accuracyScore: _feedbackMode ? accScore : null,
        ),
      );
      _messages.add(
        TalkMessage(
          isUser: false,
          japanese: tutorJp,
          translation: tutorEn,
        ),
      );
      if (goalIdx != null) _completedGoals.add(goalIdx);
      _turn += 1;
      _sending = false;
    });

    state.addXp(15);
    await Future.delayed(const Duration(milliseconds: 80));
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.scenario.titleEn,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text(
              state.t(
                '${_completedGoals.length}/${widget.scenario.goals.length} goals completed',
                '${_completedGoals.length}/${widget.scenario.goals.length} target tercapai',
              ),
              style: const TextStyle(fontSize: 12, color: RameenColors.primary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _feedbackMode = !_feedbackMode),
            child: Text(
              _feedbackMode
                  ? state.t('Feedback ON', 'Umpan Balik AKTIF')
                  : state.t('Feedback OFF', 'Umpan Balik MATI'),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: _feedbackMode
                    ? RameenColors.primary
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Goal Progress Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: Theme.of(context).colorScheme.surface,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: widget.scenario.goals.asMap().entries.map((e) {
                  final done = _completedGoals.contains(e.key);
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: done
                          ? RameenColors.jadeLight
                          : RameenColors.primaryLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          done
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 15,
                          color: done ? RameenColors.jade : RameenColors.primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          e.value,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: RameenColors.inkDark,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Chat Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (_, idx) {
                final m = _messages[idx];
                return Align(
                  alignment:
                      m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.8,
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: m.isUser
                          ? RameenColors.primary
                          : Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: m.isUser
                          ? null
                          : Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.japanese,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: m.isUser ? Colors.white : null,
                          ),
                        ),
                        if (m.translation.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            m.translation,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: m.isUser
                                  ? Colors.white70
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.62),
                            ),
                          ),
                        ],
                        if (m.feedback != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Score ${m.accuracyScore}/100 · ${m.feedback}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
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

          // Quick Reply Suggestion Chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: widget.scenario.quickReplies.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) => ActionChip(
                label: Text(
                  widget.scenario.quickReplies[idx],
                  style: const TextStyle(fontSize: 12.5),
                ),
                onPressed: () => _send(widget.scenario.quickReplies[idx]),
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Input Bar (Supports Japanese OR Romaji auto-converted by Rust!)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: state.t(
                          'Type Japanese or romaji (e.g. konnichiha)...',
                          'Ketik bahasa Jepang atau romaji (mis. konnichiha)...',
                        ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              BorderSide(color: Theme.of(context).dividerColor),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: RameenColors.primary,
                    child: IconButton(
                      tooltip: state.t('Send message', 'Kirim pesan'),
                      onPressed: _sending ? null : () => _send(_ctrl.text),
                      icon: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.send_rounded, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
