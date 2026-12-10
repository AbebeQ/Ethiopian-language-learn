import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import '../models/course_language.dart';
import '../models/language_lesson.dart';
import '../screens/login_page.dart';
import '../widgets/language_flag.dart';

class InitPage extends StatefulWidget {
  final ColorScheme dync;

  const InitPage({super.key, required this.dync});

  @override
  State<InitPage> createState() => _InitPageState();
}

class _InitPageState extends State<InitPage> {
  int _step = 0;
  String? _speakingLanguageCode = 'am';
  String? _learningLanguageCode = 'en';
  IeltsBand _targetBand = IeltsBand.fromStored('5.0');

  Future<void> _saveLanguagesAndOpenLogin({
    required String speakingLanguageCode,
    required String learningLanguageCode,
    required IeltsBand targetBand,
  }) async {
    final box = Hive.box('LocalDB');
    await box.put('preferred_speaking_language', speakingLanguageCode);
    await box.put('course_language', learningLanguageCode);
    await box.put('target_level', targetBand.score);
    await context
        .read<AppLanguageController>()
        .setSpeakingLanguage(speakingLanguageCode);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('language_setup_complete', true);

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LoginPage(
          dync: widget.dync,
          onBack: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Future<void> _skipLanguageSetup() => _saveLanguagesAndOpenLogin(
        speakingLanguageCode: 'am',
        learningLanguageCode: 'en',
        targetBand: IeltsBand.fromStored('5.0'),
      );

  Future<void> _continue() async {
    if (_step < 2 &&
        (_step == 0
            ? _speakingLanguageCode == null
            : _learningLanguageCode == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _step == 0
                ? 'Choose the language you speak to continue.'
                : 'Choose the language you want to learn to continue.',
          ),
        ),
      );
      return;
    }

    if (_step == 0) {
      setState(() => _step = 1);
      return;
    }
    if (_step == 1 && _learningLanguageCode == _speakingLanguageCode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choose a different language from the one you speak.'),
        ),
      );
      return;
    }

    if (_step == 1) {
      setState(() => _step = 2);
      return;
    }

    await _saveLanguagesAndOpenLogin(
      speakingLanguageCode: _speakingLanguageCode!,
      learningLanguageCode: _learningLanguageCode!,
      targetBand: _targetBand,
    );
  }

  @override
  Widget build(BuildContext context) {
    final knownLanguage = CourseLanguage.byCode(_speakingLanguageCode ?? 'am');
    final isBandStep = _step == 2;
    final isSpeakingStep = _step == 0;
    final selectedCode =
        isSpeakingStep ? _speakingLanguageCode : _learningLanguageCode;

    return Scaffold(
      backgroundColor: widget.dync.surface,
      appBar: AppBar(
        backgroundColor: widget.dync.surface,
        leading: _step > 0
            ? IconButton(
                onPressed: () => setState(() => _step--),
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        title: Text(knownLanguage
            .interfaceText('step')
            .replaceFirst('{step}', '${_step + 1}')),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LinearProgressIndicator(
                    value: (_step + 1) / 3,
                    color: widget.dync.secondary,
                    backgroundColor: widget.dync.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    _step == 0
                        ? knownLanguage.interfaceText('whichSpeak')
                        : _step == 1
                            ? knownLanguage.interfaceText('whichLearn')
                            : knownLanguage.interfaceText('whichLevel'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: widget.dync.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _step == 0
                        ? knownLanguage.interfaceText('iSpeak')
                        : _step == 1
                            ? knownLanguage.interfaceText('iWant')
                            : knownLanguage.interfaceText('goal'),
                    style: TextStyle(color: widget.dync.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Expanded(
              child: isBandStep
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: widget.dync.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '${CourseLanguage.byCode(_speakingLanguageCode!).localizedName(_speakingLanguageCode!)} → '
                            '${CourseLanguage.byCode(_learningLanguageCode!).localizedName(_speakingLanguageCode!)} · '
                            '${_targetBand.highestLessonLevel.localizedLabel(_speakingLanguageCode!)}',
                            style: TextStyle(
                              color: widget.dync.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: LessonLevel.values.map((level) {
                            final selected =
                                level == _targetBand.highestLessonLevel;
                            return ChoiceChip(
                              label: Text(
                                  level.localizedLabel(_speakingLanguageCode!)),
                              selected: selected,
                              onSelected: (value) {
                                if (value) {
                                  setState(() {
                                    _targetBand =
                                        IeltsBand.forLessonLevel(level);
                                  });
                                }
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                      itemCount: CourseLanguage.supported.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final language = CourseLanguage.supported[index];
                        final isSelected = selectedCode == language.code;
                        return Semantics(
                          button: true,
                          selected: isSelected,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              setState(() {
                                if (isSpeakingStep) {
                                  _speakingLanguageCode = language.code;
                                  context
                                      .read<AppLanguageController>()
                                      .setSpeakingLanguage(language.code);
                                } else {
                                  _learningLanguageCode = language.code;
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 15,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? widget.dync.primaryContainer
                                    : widget.dync.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? widget.dync.primary
                                      : widget.dync.outline
                                          .withValues(alpha: 0.35),
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  LanguageFlag(
                                    countryCode:
                                        language.code == 'en' ? 'US' : 'ET',
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      language.localizedName(
                                          _speakingLanguageCode ?? 'am'),
                                      style: TextStyle(
                                        color: widget.dync.onSurface,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: isSelected
                                        ? widget.dync.primary
                                        : widget.dync.outline,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                children: [
                  TextButton(
                    onPressed: _skipLanguageSetup,
                    child: Text(knownLanguage.interfaceText('skip')),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _continue,
                      style: FilledButton.styleFrom(
                        backgroundColor: widget.dync.primary,
                        foregroundColor: widget.dync.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        _step < 2
                            ? knownLanguage.interfaceText('continue')
                            : knownLanguage.interfaceText('continueLogin'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
