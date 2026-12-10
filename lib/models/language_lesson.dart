extension LessonLevelLocalization on LessonLevel {
  String localizedLabel(String knownLanguageCode) {
    const labels = <LessonLevel, Map<String, String>>{
      LessonLevel.a1: {
        'am': 'A1 (ጀማሪ)',
        'ti': 'A1 (ጀማሪ)',
        'om': 'A1 (Jalqabaa)',
        'aa': 'A1 (Jemari)',
        'so': 'A1 (Bilow)',
        'en': 'A1 (Jemari / Beginner)'
      },
      LessonLevel.a2: {
        'am': 'A2 (መሠረታዊ)',
        'ti': 'A2 (መሰረታዊ)',
        'om': 'A2 (Bu’uuraa)',
        'aa': 'A2 (Elementary)',
        'so': 'A2 (Hoose)',
        'en': 'A2 (Elementary)'
      },
      LessonLevel.b1: {
        'am': 'B1 (መካከለኛ)',
        'ti': 'B1 (ማእከላይ)',
        'om': 'B1 (Giddu galeessa)',
        'aa': 'B1 (Intermediate)',
        'so': 'B1 (Dhexe)',
        'en': 'B1 (Intermediate)'
      },
      LessonLevel.b2: {
        'am': 'B2 (ከመካከለኛ በላይ)',
        'ti': 'B2 (ዝሓለፈ ማእከላይ)',
        'om': 'B2 (Sadarkaa ol)',
        'aa': 'B2 (Upper-Intermediate)',
        'so': 'B2 (Dhexe Sare)',
        'en': 'B2 (Upper-Intermediate)'
      },
      LessonLevel.c1: {
        'am': 'C1 (የላቀ)',
        'ti': 'C1 (ዝለዓለ)',
        'om': 'C1 (Sadarkaa olaanaa)',
        'aa': 'C1 (Advanced)',
        'so': 'C1 (Sare)',
        'en': 'C1 (Advanced)'
      },
      LessonLevel.c2: {
        'am': 'C2 (ሊቅ / የተሟላ)',
        'ti': 'C2 (ሊቅ / ዝሞላ)',
        'om': 'C2 (Ogummaa)',
        'aa': 'C2 (Liq / Mastery)',
        'so': 'C2 (Xirfad Sare)',
        'en': 'C2 (Liq / Mastery)'
      },
    };
    return labels[this]?[knownLanguageCode] ?? label;
  }
}

enum LessonLevel {
  a1('A1 (Jemari / Beginner)'),
  a2('A2 (Elementary)'),
  b1('B1 (Intermediate)'),
  b2('B2 (Upper-Intermediate)'),
  c1('C1 (Advanced)'),
  c2('C2 (Liq / Mastery)');

  const LessonLevel(this.label);

  final String label;
}

class IeltsBand {
  final int halfScore;

  const IeltsBand._(this.halfScore);

  static const values = [
    IeltsBand._(2),
    IeltsBand._(3),
    IeltsBand._(4),
    IeltsBand._(5),
    IeltsBand._(6),
    IeltsBand._(7),
    IeltsBand._(8),
    IeltsBand._(9),
    IeltsBand._(10),
    IeltsBand._(11),
    IeltsBand._(12),
    IeltsBand._(13),
    IeltsBand._(14),
    IeltsBand._(15),
    IeltsBand._(16),
    IeltsBand._(17),
    IeltsBand._(18),
  ];

  String get score => (halfScore / 2).toStringAsFixed(1);
  String get label => highestLessonLevel.label;
  LessonLevel get highestLessonLevel => switch (halfScore) {
        <= 6 => LessonLevel.a1,
        <= 8 => LessonLevel.a2,
        <= 10 => LessonLevel.b1,
        <= 13 => LessonLevel.b2,
        <= 16 => LessonLevel.c1,
        _ => LessonLevel.c2,
      };

  static IeltsBand forLessonLevel(LessonLevel level) {
    final halfScore = switch (level) {
      LessonLevel.a1 => 6,
      LessonLevel.a2 => 8,
      LessonLevel.b1 => 10,
      LessonLevel.b2 => 13,
      LessonLevel.c1 => 16,
      LessonLevel.c2 => 18,
    };
    return values.firstWhere((band) => band.halfScore == halfScore);
  }

  static IeltsBand fromStored(String value) {
    final legacyLevel = switch (value) {
      'a1' || 'A1 (Beginner)' || 'beginner' => 6,
      'a2' || 'A2 (Elementary)' || 'elementary' => 8,
      'b1' || 'B1 (Intermediate)' || 'intermediate' => 10,
      'b2' || 'B2 (Upper-Intermediate)' => 13,
      'c1' || 'C1 (Advanced)' || 'advanced' => 16,
      'c2' || 'C2 (Proficient)' => 18,
      _ => null,
    };
    if (legacyLevel != null) {
      return values.firstWhere((band) => band.halfScore == legacyLevel);
    }

    final score = double.tryParse(value);
    if (score == null || score < 1 || score > 9 || score * 2 % 1 != 0) {
      return values[4];
    }
    return values.firstWhere((band) => band.halfScore == (score * 2).round());
  }
}

enum LessonSkill { vocabulary, grammar, pronunciation }

class LanguageLesson {
  final String id;
  final String title;
  final String sourceText;
  final String grammarNote;
  final Map<String, String> grammarNoteTranslations;
  final LessonLevel level;
  final LessonSkill skill;
  final Map<String, String> translations;

  const LanguageLesson({
    required this.id,
    required this.title,
    required this.sourceText,
    required this.grammarNote,
    this.grammarNoteTranslations = const {},
    required this.level,
    required this.skill,
    required this.translations,
  });

  factory LanguageLesson.fromJson(Map<String, dynamic> json) {
    return LanguageLesson(
      id: json['id'] as String,
      title: json['title'] as String,
      sourceText: json['sourceText'] as String,
      grammarNote: json['grammarNote'] as String,
      grammarNoteTranslations: json['grammarNoteTranslations'] is Map
          ? Map<String, String>.from(json['grammarNoteTranslations'] as Map)
          : const {},
      level: _parseLessonLevel(json['level'] as String),
      skill: LessonSkill.values.byName(json['skill'] as String),
      translations: Map<String, String>.from(json['translations'] as Map),
    );
  }

  String textFor(String languageCode) =>
      translations[languageCode] ?? translations['en'] ?? sourceText;

  String targetFor(String languageCode) => textFor(languageCode);

  String sourceFor(String languageCode) => textFor(languageCode);

  String grammarFor(String languageCode) =>
      grammarNoteTranslations[languageCode] ?? grammarNote;
}

LessonLevel _parseLessonLevel(String level) => switch (level) {
      'a1' || 'A1 (Beginner)' || 'beginner' => LessonLevel.a1,
      'a2' || 'A2 (Elementary)' || 'elementary' => LessonLevel.a2,
      'b1' || 'B1 (Intermediate)' || 'intermediate' => LessonLevel.b1,
      'b2' || 'B2 (Upper-Intermediate)' => LessonLevel.b2,
      'c1' || 'C1 (Advanced)' || 'advanced' => LessonLevel.c1,
      'c2' || 'C2 (Proficient)' => LessonLevel.c2,
      _ => throw FormatException('Unsupported lesson level: $level'),
    };
