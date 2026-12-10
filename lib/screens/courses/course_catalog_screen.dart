import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/app_api.dart';
import '../../data/course_repository.dart';
import '../../data/progress_api.dart';
import '../../models/course_language.dart';
import '../../models/language_lesson.dart';
import '../../models/learner_profile.dart';
import '../../models/learner_progress.dart';
import 'course_progress_screen.dart';
import 'lesson_practice_screen.dart';

class CourseCatalogScreen extends StatefulWidget {
  final ColorScheme colorScheme;
  final LearnerProfile learner;
  final String initialLanguageCode;
  final ValueChanged<CourseLanguage>? onLanguageChanged;
  final ValueChanged<CourseLanguage>? onSpeakingLanguageChanged;

  const CourseCatalogScreen({
    super.key,
    required this.colorScheme,
    required this.learner,
    required this.initialLanguageCode,
    this.onLanguageChanged,
    this.onSpeakingLanguageChanged,
  });

  @override
  State<CourseCatalogScreen> createState() => _CourseCatalogScreenState();
}

class _CourseCatalogScreenState extends State<CourseCatalogScreen> {
  late final Future<List<LanguageLesson>> _lessonsFuture;
  late String _languageCode;
  late String _speakingLanguageCode;
  late IeltsBand _targetBand;
  final _box = Hive.box('LocalDB');

  @override
  void initState() {
    super.initState();
    _lessonsFuture = CourseRepository.loadLessons();
    _languageCode =
        _box.get('course_language', defaultValue: widget.initialLanguageCode);
    _speakingLanguageCode =
        _box.get('preferred_speaking_language', defaultValue: 'en');
    final storedProfile = _box.get('Lang');
    final savedLevel = storedProfile is Map
        ? (storedProfile['target_level'] ?? storedProfile['starting_level'])
            ?.toString()
        : null;
    _targetBand = IeltsBand.fromStored(
      _box
          .get(
            'target_level',
            defaultValue: _box.get(
              'starting_level',
              defaultValue: savedLevel ?? '3.0',
            ),
          )
          .toString(),
    );
    if (CourseLanguage.supported
        .every((language) => language.code != _speakingLanguageCode)) {
      _speakingLanguageCode = 'en';
    }
    if (CourseLanguage.supported
        .every((language) => language.code != _languageCode)) {
      _languageCode = widget.initialLanguageCode;
    }
    _syncProgress();
  }

  String _progressScope(String sourceCode, String targetCode) =>
      '${sourceCode}_$targetCode';

  LearnerProgress _progress() => LearnerProgress.fromJson(
        _box.get(
          'course_progress_${widget.learner.userId}_${_progressScope(_speakingLanguageCode, _languageCode)}',
        ),
      );

  String get _progressScopeForSelected =>
      _progressScope(_speakingLanguageCode, _languageCode);

  Future<void> _saveCoursePair() async {
    final profile = await AppApi.getProfile();
    if (profile == null) {
      throw StateError('Could not load your profile to save this course.');
    }

    final updatedProfile = Map<String, dynamic>.from(profile)
      ..['preferred_speaking_language'] = _speakingLanguageCode
      ..['course_language'] = _languageCode
      ..['target_level'] = _targetBand.score;
    var targetProfileIndex = 0;
    var maxLanguageIndex = 0;
    for (final entry in updatedProfile.entries) {
      final index = int.tryParse(entry.key.toString());
      if (index != null && index > maxLanguageIndex) maxLanguageIndex = index;
      final language = entry.value;
      if (language is! Map) continue;
      final selected = language['Selected_lang'];
      if (selected is List &&
          selected.length > 1 &&
          selected[1].toString() == _languageCode) {
        targetProfileIndex = index ?? 0;
      }
    }

    if (targetProfileIndex == 0) {
      targetProfileIndex = maxLanguageIndex + 1;
      final language = CourseLanguage.byCode(_languageCode);
      updatedProfile[targetProfileIndex.toString()] = {
        'Selected_lang': [
          language.localizedName(_speakingLanguageCode),
          language.code,
          language.code == 'en' ? 'US' : 'ET',
        ],
        'Progress': [0, 0, 0, 0],
        'name': widget.learner.displayName,
      };
      updatedProfile['count_lang'] = targetProfileIndex;
    }

    final saved = await AppApi.saveProfile(updatedProfile);
    if (!saved) throw StateError('Could not save your selected course.');

    await _box.put('Lang', updatedProfile);
    await _box.put(
        'count_lang', updatedProfile['count_lang'] ?? maxLanguageIndex);
    await _box.put('current_lang', targetProfileIndex);
    await _box.put('preferred_speaking_language', _speakingLanguageCode);
    await _box.put('course_language', _languageCode);
  }

  Future<void> _selectLanguagePair({
    String? sourceCode,
    String? targetCode,
  }) async {
    final nextSource = sourceCode ?? _speakingLanguageCode;
    final nextTarget = targetCode ?? _languageCode;
    if (nextSource == nextTarget) return;

    final oldSource = _speakingLanguageCode;
    final oldTarget = _languageCode;
    setState(() {
      _speakingLanguageCode = nextSource;
      _languageCode = nextTarget;
    });
    await context.read<AppLanguageController>().setSpeakingLanguage(nextSource);

    try {
      await _saveCoursePair();
      widget.onSpeakingLanguageChanged?.call(CourseLanguage.byCode(nextSource));
      widget.onLanguageChanged?.call(CourseLanguage.byCode(nextTarget));
      await _syncProgress();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _speakingLanguageCode = oldSource;
        _languageCode = oldTarget;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save language choices: $error')),
      );
    }
  }

  Future<void> _selectTargetBand(IeltsBand band) async {
    final previousBand = _targetBand;
    setState(() => _targetBand = band);
    try {
      final profile = await AppApi.getProfile();
      if (profile == null) {
        throw StateError('Could not load your profile to save this level.');
      }
      final updatedProfile = Map<String, dynamic>.from(profile)
        ..['target_level'] = band.score;
      final saved = await AppApi.saveProfile(updatedProfile);
      if (!saved) throw StateError('Could not save your learning goal.');
      await _box.put('target_level', band.score);
      await _box.put('Lang', updatedProfile);
    } catch (error) {
      if (!mounted) return;
      setState(() => _targetBand = previousBand);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save learning goal: $error')),
      );
    }
  }

  Future<void> _syncProgress() async {
    final scope = _progressScopeForSelected;
    final remote = await ProgressApi.load(scope);
    if (remote == null) return;
    final key = 'course_progress_${widget.learner.userId}_$scope';
    final merged = LearnerProgress.fromJson(_box.get(key)).merge(remote);
    await _box.put(key, merged.toJson());
    await ProgressApi.save(scope, merged);
    if (mounted && scope == _progressScopeForSelected) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final language = CourseLanguage.byCode(_languageCode);
    return Scaffold(
      appBar: AppBar(
        title: Text(CourseLanguage.byCode(_speakingLanguageCode)
            .interfaceText('courses')),
        actions: [
          IconButton(
            tooltip: CourseLanguage.byCode(_speakingLanguageCode)
                .interfaceText('learningProgress'),
            icon: const Icon(Icons.insights_outlined),
            onPressed: () async {
              final lessons = await _lessonsFuture;
              if (!context.mounted) return;
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => CourseProgressScreen(
                  colorScheme: widget.colorScheme,
                  language: language,
                  speakingLanguageCode: _speakingLanguageCode,
                  targetBand: _targetBand,
                  learner: widget.learner,
                  lessons: lessons,
                ),
              ));
            },
          ),
        ],
      ),
      body: FutureBuilder<List<LanguageLesson>>(
        future: _lessonsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(CourseLanguage.byCode(_speakingLanguageCode)
                  .interfaceText('lessonsLoading')),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final lessons = snapshot.data!;
          final progress = _progress();
          final highestLessonLevel = _targetBand.highestLessonLevel;
          final selectedLessons = lessons
              .where((item) => item.level.index <= highestLessonLevel.index)
              .toList();
          final availableLessonCount = selectedLessons.length;
          final completedLessonCount = progress.completedLessonIds
              .where((id) => selectedLessons.any((lesson) => lesson.id == id))
              .length;
          final completion = availableLessonCount == 0
              ? 0.0
              : (completedLessonCount / availableLessonCount).clamp(0.0, 1.0);
          const chapterTitles = <String>[
            'alphabet',
            'vocabulary',
            'phrases',
            'grammar',
            'dialogues',
            'culture',
          ];
          const chapterIcons = <IconData>[
            Icons.sort_by_alpha,
            Icons.menu_book_outlined,
            Icons.chat_bubble_outline,
            Icons.rule_outlined,
            Icons.forum_outlined,
            Icons.public_outlined,
          ];

          final knownLanguage = CourseLanguage.byCode(_speakingLanguageCode);
          final targetLanguage = CourseLanguage.byCode(_languageCode);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: widget.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${knownLanguage.localizedName(_speakingLanguageCode)} → ${targetLanguage.localizedName(_speakingLanguageCode)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _targetBand.highestLessonLevel
                          .localizedLabel(_speakingLanguageCode),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Chapters',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              for (var index = 0; index < chapterTitles.length; index++)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: widget.colorScheme.secondaryContainer,
                      child: Icon(
                        chapterIcons[index],
                        color: widget.colorScheme.onSecondaryContainer,
                      ),
                    ),
                    title: Text(
                      knownLanguage.interfaceText(chapterTitles[index]),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('Chapter ${index + 1}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      final matchingLessons = selectedLessons.where((lesson) {
                        if (chapterTitles[index] == 'vocabulary') {
                          return lesson.skill == LessonSkill.vocabulary;
                        }
                        if (chapterTitles[index] == 'grammar') {
                          return lesson.skill == LessonSkill.grammar;
                        }
                        if (chapterTitles[index] == 'dialogues') {
                          return lesson.title.toLowerCase().contains('place') ||
                              lesson.title.toLowerCase().contains('request');
                        }
                        return true;
                      }).toList();

                      if (matchingLessons.isNotEmpty) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => LessonPracticeScreen(
                              colorScheme: widget.colorScheme,
                              learner: widget.learner,
                              lesson: matchingLessons.first,
                              lessons: lessons,
                              language: targetLanguage,
                              speakingLanguageCode: _speakingLanguageCode,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: completion,
                minHeight: 6,
                borderRadius: BorderRadius.circular(6),
              ),
              const SizedBox(height: 8),
              Text(
                '$completedLessonCount / $availableLessonCount ${knownLanguage.interfaceText('lessonsComplete')}',
              ),
              /* CHAPTER_CATALOG_ONLY
              DropdownButtonFormField<String>(
                initialValue: _speakingLanguageCode,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.record_voice_over_outlined),
                  labelText: CourseLanguage.byCode(_speakingLanguageCode)
                      .interfaceText('iSpeak'),
                ),
                items: CourseLanguage.supported
                    .where((item) => item.code != _languageCode)
                    .map((item) => DropdownMenuItem(
                          value: item.code,
                          child: Text(item.name),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) _selectLanguagePair(sourceCode: value);
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _languageCode,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.language),
                  labelText: CourseLanguage.byCode(_speakingLanguageCode)
                      .interfaceText('iWant'),
                ),
                items: CourseLanguage.supported
                    .where((item) => item.code != _speakingLanguageCode)
                    .map((item) => DropdownMenuItem(
                          value: item.code,
                          child: Text(item.name),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  _selectLanguagePair(targetCode: value);
                },
              ),
              const SizedBox(height: 18),
              Text(
                CourseLanguage.byCode(_speakingLanguageCode)
                    .interfaceText('goal'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: LessonLevel.values.map((level) {
                  final selected = _targetBand.highestLessonLevel == level;
                  return ChoiceChip(
                    label: Text(level.localizedLabel(_speakingLanguageCode)),
                    selected: selected,
                    onSelected: (value) {
                      if (value) {
                        _selectTargetBand(IeltsBand.forLessonLevel(level));
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Text(
                CourseLanguage.byCode(_speakingLanguageCode)
                    .interfaceText('chooseLevel'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              LinearProgressIndicator(
                value: completion,
                minHeight: 6,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Text(
                '$completedLessonCount / $availableLessonCount ${CourseLanguage.byCode(_speakingLanguageCode).interfaceText('lessonsComplete')}',
              ),
              Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 8),
                child: Text(
                  '${CourseLanguage.byCode(_speakingLanguageCode).interfaceText('pathTo')} ${_targetBand.highestLessonLevel.localizedLabel(_speakingLanguageCode)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (!allGoalLevelsHaveContent)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    '${CourseLanguage.byCode(_speakingLanguageCode).interfaceText('prepared')} ${_targetBand.highestLessonLevel.localizedLabel(_speakingLanguageCode)}',
                    textAlign: TextAlign.center,
                  ),
                ),
              if (certificateEarned)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => CertificateScreen(
                          colorScheme: widget.colorScheme,
                          learnerName: widget.learner.displayName,
                          speakingLanguageCode: _speakingLanguageCode,
                          learningLanguageCode: _languageCode,
                          band: _targetBand,
                        ),
                      ));
                    },
                    icon: const Icon(Icons.workspace_premium_outlined),
                    label: Text(
                      '${CourseLanguage.byCode(_speakingLanguageCode).interfaceText('viewCertificate')} ${_targetBand.highestLessonLevel.localizedLabel(_speakingLanguageCode)}',
                    ),
                  ),
                ),
              for (final level in requiredLevels) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 8),
                  child: Text(
                    level.localizedLabel(_speakingLanguageCode),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (!selectedLessons.any((lesson) => lesson.level == level))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(CourseLanguage.byCode(_speakingLanguageCode)
                        .interfaceText('prepared')),
                  ),
                for (final lesson
                    in selectedLessons.where((item) => item.level == level))
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: widget.colorScheme.secondaryContainer,
                        child: Icon(_skillIcon(lesson.skill)),
                      ),
                      title: Text(lesson.title),
                      subtitle: Text(
                          '${_skillLabel(lesson.skill)}  ·  ${lesson.sourceFor(_speakingLanguageCode)} → ${lesson.targetFor(_languageCode)}'),
                      trailing: Icon(
                        progress.completedLessonIds.contains(lesson.id)
                            ? Icons.check_circle
                            : Icons.chevron_right,
                        color: progress.completedLessonIds.contains(lesson.id)
                            ? widget.colorScheme.secondary
                            : null,
                      ),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => LessonPracticeScreen(
                          colorScheme: widget.colorScheme,
                          learner: widget.learner,
                          lesson: lesson,
                          lessons: lessons,
                          language: language,
                          speakingLanguageCode: _speakingLanguageCode,
                        ),
                      )),
                    ),
                  ),
              ],
            */
            ],
          );
        },
      ),
    );
  }

  String _skillLabel(LessonSkill skill) => switch (skill) {
        LessonSkill.vocabulary => 'Vocabulary',
        LessonSkill.grammar => 'Grammar',
        LessonSkill.pronunciation => 'Pronunciation',
      };

  IconData _skillIcon(LessonSkill skill) => switch (skill) {
        LessonSkill.vocabulary => Icons.menu_book_outlined,
        LessonSkill.grammar => Icons.rule_outlined,
        LessonSkill.pronunciation => Icons.record_voice_over_outlined,
      };
}
