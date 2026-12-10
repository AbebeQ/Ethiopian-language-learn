import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../models/course_language.dart';
import '../../models/language_lesson.dart';
import '../../models/learner_profile.dart';
import 'lesson_quiz_screen.dart';

class LessonPracticeScreen extends StatefulWidget {
  final ColorScheme colorScheme;
  final LearnerProfile learner;
  final LanguageLesson lesson;
  final List<LanguageLesson> lessons;
  final CourseLanguage language;
  final String speakingLanguageCode;

  const LessonPracticeScreen({
    super.key,
    required this.colorScheme,
    required this.learner,
    required this.lesson,
    required this.lessons,
    required this.language,
    required this.speakingLanguageCode,
  });

  @override
  State<LessonPracticeScreen> createState() => _LessonPracticeScreenState();
}

class _LessonPracticeScreenState extends State<LessonPracticeScreen> {
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _speech = SpeechToText();
  String? _speechFeedback;
  bool _isListening = false;

  String get _source => widget.lesson.sourceFor(widget.speakingLanguageCode);
  String get _target => widget.lesson.targetFor(widget.language.code);

  Future<void> _playTarget() async {
    try {
      await _tts.setLanguage(widget.language.locale);
      await _tts.speak(_target);
    } catch (_) {
      if (mounted) {
        setState(() => _speechFeedback =
            'Text-to-speech is not available for this language on this device.');
      }
    }
  }

  Future<void> _recordPronunciation() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' && mounted) {
          setState(() => _isListening = false);
        }
      },
      onError: (_) {
        if (mounted) {
          setState(() {
            _isListening = false;
            _speechFeedback =
                'Speech recognition is not available for this language on this device.';
          });
        }
      },
    );
    if (!available) {
      if (mounted) {
        setState(() =>
            _speechFeedback = 'Microphone speech recognition is unavailable.');
      }
      return;
    }
    if (mounted) {
      setState(() {
        _isListening = true;
        _speechFeedback = 'Listening…';
      });
    }
    try {
      await _speech.listen(
        localeId: widget.language.locale,
        listenFor: const Duration(seconds: 10),
        onResult: (result) {
          if (!result.finalResult || !mounted) {
            return;
          }
          final heard = result.recognizedWords.trim();
          final matches = _normalizeSpeech(heard) == _normalizeSpeech(_target);
          setState(() {
            _isListening = false;
            _speechFeedback = heard.isEmpty
                ? 'No speech detected. Try again.'
                : matches
                    ? 'Pronunciation recognized.'
                    : 'I heard: $heard';
          });
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _isListening = false;
          _speechFeedback =
              'Speech recognition could not start for this language.';
        });
      }
    }
  }

  String _normalizeSpeech(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[.,!?¿؟።፣፧፨]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  @override
  void dispose() {
    _tts.stop();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '${CourseLanguage.byCode(widget.speakingLanguageCode).localizedName(widget.speakingLanguageCode)} → ${widget.language.localizedName(widget.speakingLanguageCode)}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Text(lesson.level.localizedLabel(widget.speakingLanguageCode),
              style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 24),
          Text(_source, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text(_target, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          Text(
            CourseLanguage.byCode(widget.speakingLanguageCode)
                .interfaceText('grammar'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(lesson.grammarFor(widget.speakingLanguageCode)),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _playTarget,
                  icon: const Icon(Icons.volume_up_outlined),
                  label: Text(CourseLanguage.byCode(widget.speakingLanguageCode)
                      .interfaceText('listen')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _recordPronunciation,
                  icon: Icon(_isListening ? Icons.stop : Icons.mic_none),
                  label: Text(_isListening
                      ? CourseLanguage.byCode(widget.speakingLanguageCode)
                          .interfaceText('stop')
                      : CourseLanguage.byCode(widget.speakingLanguageCode)
                          .interfaceText('speak')),
                ),
              ),
            ],
          ),
          if (_speechFeedback != null) ...[
            const SizedBox(height: 12),
            Text(_speechFeedback!, textAlign: TextAlign.center),
          ],
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => LessonQuizScreen(
                colorScheme: widget.colorScheme,
                lesson: lesson,
                lessons: widget.lessons,
                language: widget.language,
                speakingLanguageCode: widget.speakingLanguageCode,
                learner: widget.learner,
              ),
            )),
            child: Text(CourseLanguage.byCode(widget.speakingLanguageCode)
                .interfaceText('quiz')),
          ),
        ],
      ),
    );
  }
}
