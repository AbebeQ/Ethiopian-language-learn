import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:ethiopian_languages/models/course_language.dart';
import 'package:ethiopian_languages/translator/translatorbrain.dart';
import 'package:line_icons/line_icons.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:translator/translator.dart';
import 'package:translator/translator.dart';
import 'package:provider/provider.dart';

class TranslatorScreen extends StatefulWidget {
  late ColorScheme dync;
  TranslatorScreen({required this.dync, super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  String dropdownvalue = 'English';
  String dropdownvalue2 = 'Amharic';
  TextEditingController topfield = TextEditingController();
  TextEditingController bottomfield = TextEditingController();
  GoogleTranslator translator = GoogleTranslator();

  bool islist = false;
  var langItems = [
    'Amharic',
    'Tigrigna',
    'Afaan Oromo',
    'Afar',
    'Somali',
    'English',
  ];

  Map<String, String> LangAvail = {
    "Amharic": "am",
    "Tigrigna": "ti",
    "Afaan Oromo": "om",
    "Afar": "aa",
    "Somali": "so",
    "English": "en",
  };
  FlutterTts flutterTts_2 = FlutterTts();
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = "";

  @override
  void initState() {
    super.initState();
    final box = Hive.box('LocalDB');
    final speakingCode = box.get('preferred_speaking_language');
    final learningCode = box.get('course_language');
    if (speakingCode is String) {
      dropdownvalue = CourseLanguage.byCode(speakingCode).name;
    }
    if (learningCode is String) {
      dropdownvalue2 = CourseLanguage.byCode(learningCode).name;
    }
    final knownCode = speakingCode is String ? speakingCode : 'am';
    hintText = CourseLanguage.byCode(knownCode).interfaceText('enterText');
  }

  Map<String, String> trcode = {
    "am": "am-ET",
    "ti": "ti-ET",
    "om": "om-ET",
    "aa": "aa-ET",
    "so": "so-ET",
    "en": "en-ET",
  };

  TranslatorBrain() {
    listenForPermissions();
    if (!_speechEnabled) {
      _initSpeech();
    }
  }

  String result = '';
  String hintText = '';

  void listenForPermissions() async {
    final status = await Permission.microphone.status;
    switch (status) {
      case PermissionStatus.denied:
        print(status);
        requestForPermission();
        break;
      case PermissionStatus.granted:
        break;
      case PermissionStatus.limited:
        break;
      case PermissionStatus.permanentlyDenied:
        break;
      case PermissionStatus.restricted:
        break;
      case PermissionStatus.provisional:
        // TODO: Handle this case.
        print("default");
        break;
    }
  }

  Future<void> requestForPermission() async {
    PermissionStatus x = await Permission.microphone.request();
  }

  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
  }

  void startListening(lang_code) async {
    _speechToText.initialize();
    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenFor: const Duration(seconds: 10),
      localeId: trcode[lang_code].toString(),
      cancelOnError: false,
      partialResults: true,
      listenMode: ListenMode.dictation,
    );
    print(_speechToText.isListening);
  }

  /// listen method.
  void _stopListening() async {
    await _speechToText.stop();
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      _lastWords = " ";
      _lastWords = "$_lastWords${result.recognizedWords} ";
      topfield.text = _lastWords;
      print(_lastWords);
    });
    // Translation testext =
    //     await translator.translate(_lastWords, to: lang_code);
  }

  @override
  Widget build(BuildContext context) {
    final kHeight = MediaQuery.of(context).size.height;
    final kWidth = MediaQuery.of(context).size.width;

    final kTextColor = widget.dync.onSurface;
    final kTileListBG = widget.dync.surface;
    final kTableBorder = widget.dync.primary;
    return Scaffold(
      backgroundColor: widget.dync.surface,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(kWidth * 0.1),
          // child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // SizedBox(
                //   child: Text(
                //     'Translation Made Easy',
                //     style: Theme.of(context)
                //         .textTheme
                //         .titleLarge!
                //         .copyWith(color: kTextColor, fontSize: 34),
                //     textAlign: TextAlign.end,
                //   ),
                // ),
                SizedBox(
                  height: 0.01 * kHeight,
                ),
                SizedBox(
                  child: Text(
                    context
                        .watch<AppLanguageController>()
                        .language
                        .interfaceText('translateTo'),
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: kTextColor, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.start,
                  ),
                ),
                SizedBox(
                  height: 0.01 * kHeight,
                ),
                Divider(
                  color: kTextColor,
                ),
                SizedBox(
                  height: 0.01 * kHeight,
                ),
                Form(
                  child: Column(
                    children: [
                      DropdownButtonFormField(
                        value: dropdownvalue,
                        dropdownColor: kTileListBG,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall!
                            .copyWith(color: kTextColor),
                        items: langItems
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(
                                  e,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? newValue) {
                          print(newValue);
                          setState(() {
                            dropdownvalue = newValue!;
                          });
                        },
                      ),
                      SizedBox(
                        height: 0.02 * kHeight,
                      ),
                      TextFormField(
                        controller: topfield,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: kTextColor,
                            ),
                        maxLines: 6,
                        decoration: InputDecoration(
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              width: 1,
                              color:
                                  widget.dync.outline.withValues(alpha: 0.35),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                                BorderSide(width: 2, color: kTableBorder),
                          ),
                          hintText: hintText,
                          hintStyle:
                              Theme.of(context).textTheme.titleMedium!.copyWith(
                                    color: kTextColor,
                                  ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    flutterTts_2.setLanguage(
                                        trcode[LangAvail[dropdownvalue]]
                                            .toString());
                                    print(trcode[LangAvail[dropdownvalue]]);
                                    flutterTts_2
                                        .speak(topfield.text.toString());
                                  },
                                  icon: Icon(
                                    Icons.speaker,
                                    color: kTableBorder,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      hintText = !islist
                                          ? context
                                              .watch<AppLanguageController>()
                                              .language
                                              .interfaceText('listeningDots')
                                          : context
                                              .watch<AppLanguageController>()
                                              .language
                                              .interfaceText('enterText');
                                      islist = islist ? false : true;
                                    });
                                    islist
                                        ? startListening(
                                            LangAvail[dropdownvalue])
                                        : _stopListening();
                                  },
                                  icon: Icon(
                                    islist ? Icons.cancel : Icons.mic,
                                    color: kTableBorder,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () {
                              translator
                                  .translate(topfield.text,
                                      to: LangAvail[dropdownvalue2].toString())
                                  .then((value) {
                                print(value.toString());
                                setState(() {
                                  result = value.toString();
                                });
                              });
                            },
                            icon: Icon(
                              Icons.translate,
                              color: kTableBorder,
                            ),
                          ),
                        ],
                      ),
                      DropdownButtonFormField(
                        value: dropdownvalue2,
                        dropdownColor: kTileListBG,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall!
                            .copyWith(color: kTextColor),
                        items: langItems
                            .map((e) => DropdownMenuItem(
                                  value: e,
                                  child: Row(
                                    children: [
                                      Text(
                                        e,
                                      ),
                                    ],
                                  ),
                                ))
                            .toList(),
                        onChanged: (String? value) {
                          setState(() {
                            dropdownvalue2 = value!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 0.02 * kHeight,
                ),
                Container(
                  width: double.maxFinite,
                  height: kHeight * 0.18,
                  decoration: BoxDecoration(
                      color: kTileListBG,
                      border: Border.all(
                        color: widget.dync.outline.withValues(alpha: 0.35),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      result,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium!
                          .copyWith(color: kTextColor),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    IconButton(
                      onPressed: () {
                        flutterTts_2.setLanguage(
                            trcode[LangAvail[dropdownvalue2]].toString());
                        print(trcode[LangAvail[dropdownvalue2]]);
                        flutterTts_2.speak(result.toString());
                      },
                      icon: Icon(
                        Icons.speaker,
                        color: kTableBorder,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          // ),
        ),
      ),
    );
  }
}
