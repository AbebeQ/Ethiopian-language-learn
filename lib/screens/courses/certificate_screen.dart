import 'package:flutter/material.dart';

import '../../models/course_language.dart';
import '../../models/language_lesson.dart';

class CertificateScreen extends StatelessWidget {
  final ColorScheme colorScheme;
  final String learnerName;
  final String speakingLanguageCode;
  final String learningLanguageCode;
  final IeltsBand band;

  const CertificateScreen({
    super.key,
    required this.colorScheme,
    required this.learnerName,
    required this.speakingLanguageCode,
    required this.learningLanguageCode,
    required this.band,
  });

  @override
  Widget build(BuildContext context) {
    final source = CourseLanguage.byCode(speakingLanguageCode);
    final target = CourseLanguage.byCode(learningLanguageCode);
    return Scaffold(
      appBar: AppBar(title: const Text('Your certificate')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 720),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colorScheme.tertiary, width: 3),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.12),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.workspace_premium,
                  size: 54,
                  color: colorScheme.tertiary,
                ),
                const SizedBox(height: 12),
                Text(
                  'CERTIFICATE OF ACHIEVEMENT',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                ),
                const SizedBox(height: 24),
                Text(
                  'This certifies that',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  learnerName.trim().isEmpty ? 'Language Learner' : learnerName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                ),
                const SizedBox(height: 18),
                Text(
                  'has completed the ${band.highestLessonLevel.localizedLabel(speakingLanguageCode)} ${target.localizedName(speakingLanguageCode)} course',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  '${source.localizedName(speakingLanguageCode)} → ${target.localizedName(speakingLanguageCode)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 26),
                Text(
                  'This certificate recognizes completion of the course in this app.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Text(
                  'Issued ${MaterialLocalizations.of(context).formatFullDate(DateTime.now())}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
