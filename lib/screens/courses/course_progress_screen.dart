import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../models/course_language.dart';
import '../../models/language_lesson.dart';
import '../../models/learner_profile.dart';
import '../../models/learner_progress.dart';

class CourseProgressScreen extends StatelessWidget {
  final ColorScheme colorScheme;
  final CourseLanguage language;
  final String speakingLanguageCode;
  final IeltsBand targetBand;
  final LearnerProfile learner;
  final List<LanguageLesson> lessons;

  const CourseProgressScreen({
    super.key,
    required this.colorScheme,
    required this.language,
    required this.speakingLanguageCode,
    required this.targetBand,
    required this.learner,
    required this.lessons,
  });

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('LocalDB');
    final progress = LearnerProgress.fromJson(
      box.get(
        'course_progress_${learner.userId}_${speakingLanguageCode}_${language.code}',
      ),
    );
    final totalAttempts = progress.lessonAttempts.values
        .fold<int>(0, (sum, count) => sum + count);
    final accuracy =
        totalAttempts == 0 ? 0.0 : progress.correctAnswers / totalAttempts;
    final highestLessonLevel = targetBand.highestLessonLevel;
    final goalLessons = lessons
        .where((lesson) => lesson.level.index <= highestLessonLevel.index)
        .toList();
    final completedGoalLessons = progress.completedLessonIds
        .where((id) => goalLessons.any((lesson) => lesson.id == id))
        .length;
    final goalLevels = LessonLevel.values
        .where((level) => level.index <= highestLessonLevel.index);
    final certificateEarned = goalLessons.isNotEmpty &&
        goalLevels.every(
          (level) => goalLessons.any((lesson) => lesson.level == level),
        ) &&
        completedGoalLessons == goalLessons.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Learning progress')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${CourseLanguage.byCode(speakingLanguageCode).localizedName(speakingLanguageCode)} → ${language.localizedName(speakingLanguageCode)}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
              'Certificate goal: ${targetBand.highestLessonLevel.localizedLabel(speakingLanguageCode)}'),
          const SizedBox(height: 18),
          Text(
              '$completedGoalLessons / ${goalLessons.length} lessons completed toward your goal'),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: goalLessons.isEmpty
                ? 0
                : completedGoalLessons / goalLessons.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 24),
          if (certificateEarned)
            Card(
              color: colorScheme.tertiaryContainer,
              child: ListTile(
                leading: Icon(
                  Icons.workspace_premium,
                  color: colorScheme.onTertiaryContainer,
                ),
                title: const Text('Certificate earned'),
                subtitle: Text(targetBand.highestLessonLevel
                    .localizedLabel(speakingLanguageCode)),
              ),
            )
          else
            Text(
              'Complete every lesson in the A1–${highestLessonLevel.localizedLabel(speakingLanguageCode)} path for ${targetBand.highestLessonLevel.localizedLabel(speakingLanguageCode)} to earn your certificate.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              _ProgressMetric(
                  label: 'Quiz attempts',
                  value: '$totalAttempts',
                  color: colorScheme),
              const SizedBox(width: 12),
              _ProgressMetric(
                  label: 'Accuracy',
                  value: '${(accuracy * 100).round()}%',
                  color: colorScheme),
            ],
          ),
          const SizedBox(height: 24),
          for (final level in LessonLevel.values
              .where((item) => item.index <= highestLessonLevel.index)) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 8),
              child: Text(level.localizedLabel(speakingLanguageCode),
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final lesson
                in goalLessons.where((item) => item.level == level))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(lesson.title),
                subtitle: Text(
                    '${progress.lessonAttempts[lesson.id] ?? 0} quiz attempts'),
                trailing: Icon(
                  progress.completedLessonIds.contains(lesson.id)
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: progress.completedLessonIds.contains(lesson.id)
                      ? colorScheme.secondary
                      : null,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ProgressMetric extends StatelessWidget {
  final String label;
  final String value;
  final ColorScheme color;

  const _ProgressMetric(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.secondaryContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(label),
          ],
        ),
      ),
    );
  }
}
