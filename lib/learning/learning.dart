import 'dart:convert';
import 'dart:math';

import 'package:ethiopian_languages/learning/progress.dart';
import 'package:ethiopian_languages/progress_brain.dart/progress.dart';
import 'package:text_to_speech/text_to_speech.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:translator/translator.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:ethiopian_languages/models/course_language.dart';

double height = 250;

class questionsUi extends StatefulWidget {
  final String topic;
  late ColorScheme dync;
  questionsUi({required this.topic, required this.dync});

  @override
  State<questionsUi> createState() => _questionsUiState();
}

class _questionsUiState extends State<questionsUi> {
  late int Randint;
  Color answer_opition = Colors.white;
  bool Popin_correct = false;
  bool Popin_incorrect = false;
  double Progress = 0;
  late List Question;
  List UQuestion = [];
  late String lang;
  late String lang_code;
  String? _loadError;
  progress prog = progress();

  var box = Hive.box("LocalDB");
  FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    final langData = box.get("Lang");
    final rawData = box.get("Data_downloaded");
    final translatedQuestions = box.get(widget.topic);

    if (langData is! Map || rawData is! Map || translatedQuestions is! List) {
      final speakingCode =
          box.get('preferred_speaking_language', defaultValue: 'am').toString();
      _loadError = CourseLanguage.byCode(speakingCode)
          .interfaceText('lessonsUnavailable');
      return;
    }

    final selectedLanguage =
        langData[box.get("current_lang").toString()]['Selected_lang'];
    final englishQuestions = rawData[widget.topic];
    if (selectedLanguage is! List ||
        selectedLanguage.length < 2 ||
        englishQuestions is! List) {
      final speakingCode =
          box.get('preferred_speaking_language', defaultValue: 'am').toString();
      _loadError = CourseLanguage.byCode(speakingCode)
          .interfaceText('lessonsUnavailable');
      return;
    }

    Question = translatedQuestions;
    lang = selectedLanguage[0].toString();
    lang_code = selectedLanguage[1].toString();

    for (var index = 0; index < Question.length; index++) {
      UQuestion.add([englishQuestions[index], Question[index]]);
    }
    print(UQuestion.isNotEmpty);
    Random RandomNumber = Random();
    Randint = RandomNumber.nextInt(4);
    UQuestion.shuffle();
  }

  int nextQuestion() {
    Random RandomNumber = Random();
    Randint = RandomNumber.nextInt(4);
    UQuestion.shuffle();
    return Randint;
  }

  Widget build(BuildContext context) {
    if (_loadError != null) {
      return Scaffold(
        backgroundColor: widget.dync.surface,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _loadError!,
              textAlign: TextAlign.center,
              style: TextStyle(color: widget.dync.onSurface),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: Scaffold(
        backgroundColor: widget.dync.surface,
        body: Stack(children: [
          Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height / 17,
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Icon(Icons.arrow_back_ios_new_sharp)),
                    LinearPercentIndicator(
                      progressColor: widget.dync.secondary,
                      percent: Progress,
                      width: MediaQuery.of(context).size.width / 1.5,
                    ),
                    Icon(Icons.report)
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                        child: Text(
                      "${(UQuestion[Randint][0])} in ${lang}",
                      style: TextStyle(fontSize: 20),
                    )),
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 10,
                    ),
                    GestureDetector(
                      onTap: () async {
                        flutterTts.setLanguage(trcode[lang_code].toString());

                        flutterTts.speak(UQuestion[Randint][1]);
                      },
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: widget.dync.secondaryContainer,
                            borderRadius:
                                BorderRadius.all(Radius.circular(30))),
                        child: Icon(
                          Icons.audio_file,
                          color: widget.dync.onSecondaryContainer,
                        ),
                      ),
                    )
                  ],
                ),
                flex: 2,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      AnswerOptions(UQuestion[0][1], UQuestion[Randint][1]),
                      AnswerOptions(UQuestion[1][1], UQuestion[Randint][1]),
                      AnswerOptions(UQuestion[2][1], UQuestion[Randint][1]),
                      AnswerOptions(UQuestion[3][1], UQuestion[Randint][1]),
                    ],
                  ),
                ),
                flex: 2,
              )
            ],
          ),
          Incorrect(context),
          correct(context)
        ]),
      ),
    );
  }

  Visibility Incorrect(BuildContext context) {
    return Visibility(
      visible: Popin_incorrect,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: AnimatedContainer(
          duration: Duration(seconds: 2),
          height: MediaQuery.of(context).size.height / 4,
          width: double.infinity,
          color: widget.dync.error,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context
                      .watch<AppLanguageController>()
                      .language
                      .interfaceText('incorrect'),
                  style: TextStyle(
                      color: widget.dync.onError,
                      fontSize: 30,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  context
                      .watch<AppLanguageController>()
                      .language
                      .interfaceText('correctAnswer'),
                  style: TextStyle(
                      color: widget.dync.onError,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  UQuestion[Randint][1],
                  style: TextStyle(
                      color: widget.dync.onError,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      Randint = nextQuestion();
                      Popin_incorrect = false;
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.all(0),
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      color: widget.dync.surface,
                    ),
                    child: Text(
                      context
                          .watch<AppLanguageController>()
                          .language
                          .interfaceText('gotIt'),
                      style: TextStyle(
                          color: widget.dync.onSurface,
                          fontSize: 25,
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Visibility correct(BuildContext context) {
    return Visibility(
      visible: Popin_correct,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: MediaQuery.of(context).size.height / 4,
          width: double.infinity,
          color: widget.dync.secondary,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context
                      .watch<AppLanguageController>()
                      .language
                      .interfaceText('awesome'),
                  style: TextStyle(
                      color: widget.dync.onSecondary,
                      fontSize: 30,
                      fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      Randint = nextQuestion();
                      Popin_correct = false;
                      if (Progress <= 0.8) {
                        Progress += 0.2;
                      } else {
                        prog.progress_update(0);
                        Navigator.of(context).pushReplacement(MaterialPageRoute(
                            builder: (context) => IndProgress(
                                  data: widget.topic,
                                  dync: widget.dync,
                                )));
                      }
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.all(0),
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      color: widget.dync.surface,
                    ),
                    child: Text(
                      context
                          .watch<AppLanguageController>()
                          .language
                          .interfaceText('continueLearning'),
                      style: TextStyle(
                          color: widget.dync.onSurface,
                          fontSize: 25,
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Expanded AnswerOptions(String value, String answer) {
    return Expanded(
        child: GestureDetector(
      onTap: () {
        if (value == answer) {
          setState(() {
            Popin_correct = true;
          });
        } else {
          setState(() {
            Popin_incorrect = true;
          });
        }
      },
      child: Container(
        margin: EdgeInsets.all(8),
        width: double.infinity,
        decoration: BoxDecoration(
            color: widget.dync.primaryContainer,
            border: Border.all(
              color: widget.dync.outline.withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.all(Radius.circular(20))),
        child: Center(
            child: Text(
          value,
          style: TextStyle(
              color: widget.dync.onPrimaryContainer,
              fontSize: 15,
              fontWeight: FontWeight.bold),
        )),
      ),
    ));
  }
}

Map<String, String> trcode = {
  "am": "am-ET",
  "ti": "ti-ET",
  "om": "om-ET",
  "aa": "aa-ET",
  "so": "so-ET",
  "en": "en-ET",
};
