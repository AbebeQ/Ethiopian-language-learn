class LearnerProgress {
  final Set<String> completedLessonIds;
  final Map<String, int> lessonAttempts;
  final int correctAnswers;

  const LearnerProgress({
    this.completedLessonIds = const {},
    this.lessonAttempts = const {},
    this.correctAnswers = 0,
  });

  factory LearnerProgress.fromJson(dynamic value) {
    if (value is! Map) return const LearnerProgress();
    final attempts = value['lessonAttempts'];
    return LearnerProgress(
      completedLessonIds: Set<String>.from(
        (value['completedLessonIds'] as List? ?? const [])
            .map((id) => id.toString()),
      ),
      lessonAttempts: attempts is Map
          ? attempts.map((key, count) => MapEntry(key.toString(), count as int))
          : const {},
      correctAnswers: value['correctAnswers'] as int? ?? 0,
    );
  }

  LearnerProgress recordAnswer(String lessonId, {required bool correct}) {
    final updatedAttempts = Map<String, int>.from(lessonAttempts);
    updatedAttempts[lessonId] = (updatedAttempts[lessonId] ?? 0) + 1;
    final updatedCompleted = Set<String>.from(completedLessonIds);
    if (correct) updatedCompleted.add(lessonId);
    return LearnerProgress(
      completedLessonIds: updatedCompleted,
      lessonAttempts: updatedAttempts,
      correctAnswers: correctAnswers + (correct ? 1 : 0),
    );
  }

  LearnerProgress merge(LearnerProgress other) {
    final mergedAttempts = Map<String, int>.from(lessonAttempts);
    for (final entry in other.lessonAttempts.entries) {
      mergedAttempts[entry.key] = (mergedAttempts[entry.key] ?? 0) > entry.value
          ? mergedAttempts[entry.key]!
          : entry.value;
    }
    return LearnerProgress(
      completedLessonIds: {...completedLessonIds, ...other.completedLessonIds},
      lessonAttempts: mergedAttempts,
      correctAnswers: correctAnswers > other.correctAnswers
          ? correctAnswers
          : other.correctAnswers,
    );
  }

  Map<String, dynamic> toJson() => {
        'completedLessonIds': completedLessonIds.toList(),
        'lessonAttempts': lessonAttempts,
        'correctAnswers': correctAnswers,
      };
}
