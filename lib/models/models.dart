import 'package:flutter/material.dart';

enum JlptLevel {
  n5('N5', 'Beginner', 'Pemula'),
  n4('N4', 'Elementary', 'Dasar'),
  n3('N3', 'Intermediate', 'Menengah'),
  n2('N2', 'Upper Intermediate', 'Menengah Atas'),
  n1('N1', 'Advanced', 'Mahir');

  final String code;
  final String labelEn;
  final String labelId;
  const JlptLevel(this.code, this.labelEn, this.labelId);

  Color get badgeColor {
    switch (this) {
      case JlptLevel.n5:
        return const Color(0xFFE07A5F);
      case JlptLevel.n4:
        return const Color(0xFFD94826);
      case JlptLevel.n3:
        return const Color(0xFFC23B22);
      case JlptLevel.n2:
        return const Color(0xFF9E2B19);
      case JlptLevel.n1:
        return const Color(0xFF6B1D12);
    }
  }
}

class KanaChar {
  final String kana;
  final String romaji;
  final String row;
  final String tip;
  const KanaChar({
    required this.kana,
    required this.romaji,
    required this.row,
    this.tip = '',
  });
}

class VocabItem {
  final String id;
  final String japanese;
  final String reading;
  final String romaji;
  final String meaningEn;
  final String meaningId;
  final JlptLevel level;
  final String exampleJp;
  final String exampleEn;
  final String category; // vocab, kanji, grammar, kana

  const VocabItem({
    required this.id,
    required this.japanese,
    required this.reading,
    required this.romaji,
    required this.meaningEn,
    required this.meaningId,
    required this.level,
    required this.exampleJp,
    required this.exampleEn,
    this.category = 'vocab',
  });
}

class DrillQuestion {
  final String id;
  final String section; // READING, MEANING, KANJI, GRAMMAR
  final String promptLabel;
  final String mainText;
  final String? subReading;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? vocabId;

  const DrillQuestion({
    required this.id,
    required this.section,
    required this.promptLabel,
    required this.mainText,
    this.subReading,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.vocabId,
  });
}

class StudyChapter {
  final String id;
  final String badge; // あ, ア, 1, 2...
  final String chapterTag; // CH 0, CH 1...
  final String title;
  final String subtitle;
  final JlptLevel level;
  final int totalLessons;
  final List<String> previewTokens;
  final String tipText;
  final bool isKana;
  final bool isKatakana;

  const StudyChapter({
    required this.id,
    required this.badge,
    required this.chapterTag,
    required this.title,
    required this.subtitle,
    required this.level,
    required this.totalLessons,
    required this.previewTokens,
    required this.tipText,
    this.isKana = false,
    this.isKatakana = false,
  });
}

class CustomWordList {
  final String id;
  final String name;
  final String description;
  final int colorValue;
  final List<String> wordIds;
  final bool isPublic;

  const CustomWordList({
    required this.id,
    required this.name,
    required this.description,
    required this.colorValue,
    required this.wordIds,
    this.isPublic = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'colorValue': colorValue,
        'wordIds': wordIds,
        'isPublic': isPublic,
      };

  factory CustomWordList.fromJson(Map<String, dynamic> j) => CustomWordList(
        id: j['id'] as String,
        name: j['name'] as String,
        description: (j['description'] as String?) ?? '',
        colorValue: (j['colorValue'] as int?) ?? 0xFFD94826,
        wordIds: List<String>.from(j['wordIds'] ?? const []),
        isPublic: (j['isPublic'] as bool?) ?? false,
      );
}

class CommunityList {
  final String id;
  final String author;
  final String postedAgo;
  final String coverJapanese;
  final String coverSamples;
  final String title;
  final List<String> tags;
  final int savedCount;
  final int likes;
  final int colorValue;
  final JlptLevel level;
  final List<String> wordIds;

  const CommunityList({
    required this.id,
    required this.author,
    required this.postedAgo,
    required this.coverJapanese,
    required this.coverSamples,
    required this.title,
    required this.tags,
    required this.savedCount,
    required this.likes,
    required this.colorValue,
    required this.level,
    required this.wordIds,
  });
}

class RadioLine {
  final String speaker;
  final String japanese;
  final String furigana;
  final String translation;
  final int startSec;
  final String chapterTitle;
  final String chapterEn;

  const RadioLine({
    required this.speaker,
    required this.japanese,
    required this.furigana,
    required this.translation,
    required this.startSec,
    required this.chapterTitle,
    required this.chapterEn,
  });
}

class RadioEpisode {
  final String id;
  final int number;
  final String greeting;
  final String titleJp;
  final String titleEn;
  final String dateLabel;
  final int durationMin;
  final JlptLevel level;
  final List<RadioLine> lines;

  const RadioEpisode({
    required this.id,
    required this.number,
    required this.greeting,
    required this.titleJp,
    required this.titleEn,
    required this.dateLabel,
    required this.durationMin,
    required this.level,
    required this.lines,
  });
}

class TalkScenario {
  final String id;
  final String titleEn;
  final String titleJp;
  final String yourRole;
  final String tutorRole;
  final String openingMsgJp;
  final String openingMsgEn;
  final List<String> goals;
  final List<String> quickReplies;
  final List<String> sampleTutorReplies;
  final JlptLevel level;

  const TalkScenario({
    required this.id,
    required this.titleEn,
    required this.titleJp,
    required this.yourRole,
    required this.tutorRole,
    required this.openingMsgJp,
    required this.openingMsgEn,
    required this.goals,
    required this.quickReplies,
    required this.sampleTutorReplies,
    required this.level,
  });
}

class TalkMessage {
  final bool isUser;
  final String japanese;
  final String translation;
  final String? feedback;
  final int? accuracyScore;

  const TalkMessage({
    required this.isUser,
    required this.japanese,
    required this.translation,
    this.feedback,
    this.accuracyScore,
  });
}

class MockQuestion {
  final String id;
  final JlptLevel level;
  final String sectionJp; // 言語知識（文字・語彙）, 文法, 読解
  final String sentencePrefix;
  final String underlinedWord;
  final String sentenceSuffix;
  final String furiganaSentence;
  final String instructionJp;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const MockQuestion({
    required this.id,
    required this.level,
    required this.sectionJp,
    required this.sentencePrefix,
    required this.underlinedWord,
    required this.sentenceSuffix,
    required this.furiganaSentence,
    required this.instructionJp,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class MockTestResult {
  final String id;
  final JlptLevel level;
  final String mode; // Exam 90m, Practice, Mini Mock
  final int score;
  final int total;
  final int durationSec;
  final DateTime date;

  const MockTestResult({
    required this.id,
    required this.level,
    required this.mode,
    required this.score,
    required this.total,
    required this.durationSec,
    required this.date,
  });

  double get percent => total == 0 ? 0 : score / total;
  bool get passed => percent >= 0.6;

  Map<String, dynamic> toJson() => {
        'id': id,
        'level': level.code,
        'mode': mode,
        'score': score,
        'total': total,
        'durationSec': durationSec,
        'date': date.toIso8601String(),
      };

  factory MockTestResult.fromJson(Map<String, dynamic> j) => MockTestResult(
        id: j['id'] as String,
        level: JlptLevel.values.firstWhere(
          (l) => l.code == j['level'],
          orElse: () => JlptLevel.n5,
        ),
        mode: j['mode'] as String,
        score: j['score'] as int,
        total: j['total'] as int,
        durationSec: j['durationSec'] as int,
        date: DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime.now(),
      );
}

class StampItem {
  final String id;
  final String category; // Japanese Cuisine, Wagashi Sweets, Tradition, Landmarks
  final String nameJp;
  final String nameEn;
  final IconData icon;
  final Color tint;

  const StampItem({
    required this.id,
    required this.category,
    required this.nameJp,
    required this.nameEn,
    required this.icon,
    required this.tint,
  });
}

class AvatarConfig {
  final int hairStyle; // 0..10
  final int hairColorValue;
  final int skinColorValue;
  final int shirtColorValue;
  final int eyeStyle; // 0..3

  const AvatarConfig({
    this.hairStyle = 6,
    this.hairColorValue = 0xFF7A4424,
    this.skinColorValue = 0xFFF2C9A0,
    this.shirtColorValue = 0xFFD94826,
    this.eyeStyle = 0,
  });

  AvatarConfig copyWith({
    int? hairStyle,
    int? hairColorValue,
    int? skinColorValue,
    int? shirtColorValue,
    int? eyeStyle,
  }) =>
      AvatarConfig(
        hairStyle: hairStyle ?? this.hairStyle,
        hairColorValue: hairColorValue ?? this.hairColorValue,
        skinColorValue: skinColorValue ?? this.skinColorValue,
        shirtColorValue: shirtColorValue ?? this.shirtColorValue,
        eyeStyle: eyeStyle ?? this.eyeStyle,
      );

  Map<String, dynamic> toJson() => {
        'hairStyle': hairStyle,
        'hairColorValue': hairColorValue,
        'skinColorValue': skinColorValue,
        'shirtColorValue': shirtColorValue,
        'eyeStyle': eyeStyle,
      };

  factory AvatarConfig.fromJson(Map<String, dynamic> j) => AvatarConfig(
        hairStyle: (j['hairStyle'] as int?) ?? 6,
        hairColorValue: (j['hairColorValue'] as int?) ?? 0xFF7A4424,
        skinColorValue: (j['skinColorValue'] as int?) ?? 0xFFF2C9A0,
        shirtColorValue: (j['shirtColorValue'] as int?) ?? 0xFFD94826,
        eyeStyle: (j['eyeStyle'] as int?) ?? 0,
      );
}
