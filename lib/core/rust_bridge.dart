import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';

typedef _FreeStrNative = Void Function(Pointer<Utf8>);
typedef _FreeStrDart = void Function(Pointer<Utf8>);

typedef _NoArgStrNative = Pointer<Utf8> Function();
typedef _NoArgStrDart = Pointer<Utf8> Function();

typedef _OneStrNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef _OneStrDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef _MatchQueryNative = Int32 Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);
typedef _MatchQueryDart = int Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);

typedef _ArcadeCalcNative = Int32 Function(Int32, Int32, Int32);
typedef _ArcadeCalcDart = int Function(int, int, int);

/// FFI bridge connecting Flutter UI to the native Rust `rameen_core` library.
class RustCoreBridge {
  static final RustCoreBridge instance = RustCoreBridge._();

  DynamicLibrary? _lib;
  _FreeStrDart? _freeStr;
  _NoArgStrDart? _coreVersion;
  _OneStrDart? _kanaToRomaji;
  _OneStrDart? _romajiToHiragana;
  _MatchQueryDart? _matchesQuery;
  _OneStrDart? _sm2ReviewJson;
  _OneStrDart? _scoreMockJson;
  _OneStrDart? _evalTalkJson;
  _ArcadeCalcDart? _arcadeCalc;

  bool get isNativeLoaded => _lib != null;

  RustCoreBridge._() {
    _load();
  }

  void _load() {
    try {
      if (Platform.isAndroid) {
        _lib = DynamicLibrary.open('librameen_core.so');
      } else if (Platform.isWindows) {
        _lib = DynamicLibrary.open('rameen_core.dll');
      } else if (Platform.isLinux) {
        _lib = DynamicLibrary.open('librameen_core.so');
      } else if (Platform.isIOS || Platform.isMacOS) {
        _lib = DynamicLibrary.process();
      }
      final lib = _lib;
      if (lib == null) return;
      _freeStr = lib.lookupFunction<_FreeStrNative, _FreeStrDart>(
          'rameen_free_string');
      _coreVersion = lib.lookupFunction<_NoArgStrNative, _NoArgStrDart>(
          'rameen_core_version');
      _kanaToRomaji = lib.lookupFunction<_OneStrNative, _OneStrDart>(
          'rameen_kana_to_romaji');
      _romajiToHiragana = lib.lookupFunction<_OneStrNative, _OneStrDart>(
          'rameen_romaji_to_hiragana');
      _matchesQuery = lib.lookupFunction<_MatchQueryNative, _MatchQueryDart>(
          'rameen_matches_query');
      _sm2ReviewJson = lib.lookupFunction<_OneStrNative, _OneStrDart>(
          'rameen_sm2_review_json');
      _scoreMockJson = lib.lookupFunction<_OneStrNative, _OneStrDart>(
          'rameen_score_mock_exam_json');
      _evalTalkJson = lib.lookupFunction<_OneStrNative, _OneStrDart>(
          'rameen_evaluate_talk_turn_json');
      _arcadeCalc = lib.lookupFunction<_ArcadeCalcNative, _ArcadeCalcDart>(
          'rameen_arcade_calc_points');
    } catch (_) {
      _lib = null;
    }
  }

  String _takeRustString(Pointer<Utf8> ptr) {
    if (ptr == nullptr) return '';
    final out = ptr.toDartString();
    _freeStr?.call(ptr);
    return out;
  }

  String _callOneStr(_OneStrDart fn, String input) {
    final ptr = input.toNativeUtf8();
    try {
      return _takeRustString(fn(ptr));
    } finally {
      malloc.free(ptr);
    }
  }

  String get coreVersion {
    final fn = _coreVersion;
    if (fn == null) return 'rameen-core 1.0.0 (fallback)';
    return _takeRustString(fn());
  }

  String kanaToRomaji(String input) {
    final fn = _kanaToRomaji;
    if (fn == null) return input;
    return _callOneStr(fn, input);
  }

  String romajiToHiragana(String input) {
    final fn = _romajiToHiragana;
    if (fn == null) return input;
    return _callOneStr(fn, input);
  }

  bool matchesQuery(
      String query, String japanese, String reading, String meaning) {
    final fn = _matchesQuery;
    if (fn == null) {
      final q = query.trim().toLowerCase();
      return q.isEmpty ||
          japanese.toLowerCase().contains(q) ||
          reading.toLowerCase().contains(q) ||
          meaning.toLowerCase().contains(q);
    }
    final pq = query.toNativeUtf8();
    final pj = japanese.toNativeUtf8();
    final pr = reading.toNativeUtf8();
    final pm = meaning.toNativeUtf8();
    try {
      return fn(pq, pj, pr, pm) == 1;
    } finally {
      malloc.free(pq);
      malloc.free(pj);
      malloc.free(pr);
      malloc.free(pm);
    }
  }

  Map<String, dynamic> computeSm2({
    required int repetitions,
    required int intervalDays,
    required double easeFactor,
    required int quality,
  }) {
    final payload = jsonEncode({
      'repetitions': repetitions,
      'interval_days': intervalDays,
      'ease_factor': easeFactor,
      'quality': quality,
    });
    final fn = _sm2ReviewJson;
    if (fn != null) {
      final res = _callOneStr(fn, payload);
      return jsonDecode(res) as Map<String, dynamic>;
    }
    final nextReps = quality < 3 ? 0 : repetitions + 1;
    final nextInterval = nextReps <= 1 ? 1 : (nextReps == 2 ? 6 : intervalDays * 2);
    return {
      'repetitions': nextReps,
      'interval_days': nextInterval,
      'ease_factor': easeFactor,
      'mastery_percent': ((nextReps.clamp(0, 6) / 6) * 100).round(),
      'next_label': nextInterval == 1 ? 'Tomorrow' : 'In $nextInterval days',
    };
  }

  Map<String, dynamic> scoreMockExam({
    required String level,
    required int durationSec,
    required List<Map<String, dynamic>> sections,
  }) {
    final payload = jsonEncode({
      'level': level,
      'duration_sec': durationSec,
      'sections': sections,
    });
    final fn = _scoreMockJson;
    if (fn != null) {
      final res = _callOneStr(fn, payload);
      return jsonDecode(res) as Map<String, dynamic>;
    }
    int correct = 0;
    int total = 0;
    for (final s in sections) {
      correct += (s['correct'] as int);
      total += (s['total'] as int);
    }
    final scaled = total == 0 ? 0 : ((correct / total) * 180).round();
    return {
      'level': level,
      'raw_correct': correct,
      'raw_total': total,
      'scaled_score': scaled,
      'pass_threshold': 80,
      'passed': scaled >= 80,
      'grade_badge': scaled >= 80 ? 'B · Pass' : 'D · Keep Climbing',
      'pace_sec_per_q': total == 0 ? 0 : durationSec ~/ total,
      'sections': sections,
      'advice': 'Review missed items in your Rameen Library.',
    };
  }

  Map<String, dynamic> evaluateTalkTurn({
    required String userText,
    required String scenarioId,
    required int turnIndex,
    required String level,
  }) {
    final payload = jsonEncode({
      'user_text': userText,
      'scenario_id': scenarioId,
      'turn_index': turnIndex,
      'level': level,
    });
    final fn = _evalTalkJson;
    if (fn != null) {
      final res = _callOneStr(fn, payload);
      return jsonDecode(res) as Map<String, dynamic>;
    }
    return {
      'normalized_japanese': userText,
      'accuracy_score': 84,
      'grammar_score': 86,
      'naturalness_score': 85,
      'feedback': 'Great effort! Use polite endings like です / ます.',
      'tutor_reply_jp': 'なるほど、いいですね！もう少し詳しく教えてください。',
      'tutor_reply_en': 'I see, that sounds great! Could you tell me a bit more?',
      'completed_goal_index': turnIndex < 3 ? turnIndex : null,
    };
  }

  int calcArcadePoints(int basePoints, int combo, int speedBonus) {
    final fn = _arcadeCalc;
    if (fn != null) {
      return fn(basePoints, combo, speedBonus);
    }
    return (basePoints * (1 + combo * 0.15)).round() + speedBonus;
  }
}
