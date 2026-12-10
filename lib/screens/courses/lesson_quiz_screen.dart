import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../data/progress_api.dart';
import '../../models/course_language.dart';
import '../../models/language_lesson.dart';
import '../../models/learner_profile.dart';
import '../../models/learner_progress.dart';

class LessonQuizScreen extends StatefulWidget {
  final ColorScheme colorScheme;
  final LanguageLesson lesson;
  final List<LanguageLesson> lessons;
  final CourseLanguage language;
  final String speakingLanguageCode;
  final LearnerProfile learner;

  const LessonQuizScreen({
    super.key,
    required this.colorScheme,
    required this.lesson,
    required this.lessons,
    required this.language,
    required this.speakingLanguageCode,
    required this.learner,
  });

  @override
  State<LessonQuizScreen> createState() => _LessonQuizScreenState();
}

class _LessonQuizScreenState extends State<LessonQuizScreen> {
  String? _selectedAnswer;

  List<String> get _choices {
    final answer = widget.lesson.targetFor(widget.language.code);
    final distractors = widget.lessons
        .where((lesson) => lesson.id != widget.lesson.id)
        .map((lesson) => lesson.targetFor(widget.language.code))
        .where((value) => value != answer)
        .toSet()
        .toList();
    distractors.shuffle(Random(widget.lesson.id.hashCode));
    final options = [...distractors.take(3), answer]
      ..shuffle(Random(widget.lesson.id.hashCode ^ 31));
    return options;
  }

  Future<void> _answer(String answer) async {
    if (_selectedAnswer != null) return;
    final isCorrect = answer == widget.lesson.targetFor(widget.language.code);
    final courseScope =
        '${widget.speakingLanguageCode}_${widget.language.code}';
    final key = 'course_progress_${widget.learner.userId}_$courseScope';
    final box = Hive.box('LocalDB');
    final progress = LearnerProgress.fromJson(box.get(key));
    final updated = progress.recordAnswer(widget.lesson.id, correct: isCorrect);
    await box.put(key, updated.toJson());
    if (mounted) setState(() => _selectedAnswer = answer);
    unawaited(ProgressApi.save(courseScope, updated));
  }

  @override
  Widget build(BuildContext context) {
    final answer = widget.lesson.targetFor(widget.language.code);
    final choices = _choices;
    return Scaffold(
      appBar: AppBar(title: const Text('Lesson quiz')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.language.localizedName(widget.speakingLanguageCode),
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 24),
            Text(
                'Translate ${CourseLanguage.byCode(widget.speakingLanguageCode).localizedName(widget.speakingLanguageCode)} into ${widget.language.localizedName(widget.speakingLanguageCode)}:',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(widget.lesson.sourceFor(widget.speakingLanguageCode),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            for (final choice in choices)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  onPressed:
                      _selectedAnswer == null ? () => _answer(choice) : null,
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.all(16),
                    side: BorderSide(
                      color: _selectedAnswer == choice
                          ? (choice == answer
                              ? widget.colorScheme.secondary
                              : widget.colorScheme.error)
                          : widget.colorScheme.outline,
                      width: _selectedAnswer == choice ? 2 : 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(choice,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
              ),
            if (_selectedAnswer != null) ...[
              const SizedBox(height: 12),
              Text(
                _selectedAnswer == answer
                    ? CourseLanguage.byCode(widget.speakingLanguageCode)
                        .interfaceText('correct')
                    : 'Correct answer: $answer',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  if (_selectedAnswer == answer) {
                    Navigator.of(context).pop();
                  } else {
                    setState(() => _selectedAnswer = null);
                  }
                },
                child: Text(_selectedAnswer == answer
                    ? CourseLanguage.byCode(widget.speakingLanguageCode)
                        .interfaceText('done')
                    : CourseLanguage.byCode(widget.speakingLanguageCode)
                        .interfaceText('tryAgain')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
