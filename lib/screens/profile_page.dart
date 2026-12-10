import 'dart:async';
import 'dart:typed_data';
import 'package:cool_dropdown/cool_dropdown.dart';
import 'package:cool_dropdown/models/cool_dropdown_item.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ethiopian_languages/ResourcePage/Resource.dart';
import 'package:ethiopian_languages/ResourcePage/additionallang.dart';
import 'package:ethiopian_languages/chatroom/activity.dart';
import 'package:ethiopian_languages/leaderboard/leaderboard.dart';
import 'package:ethiopian_languages/progress_brain.dart/progress.dart';
import 'package:ethiopian_languages/screens/image.dart';
import 'package:ethiopian_languages/screens/initallang.dart';
import 'package:ethiopian_languages/screens/login_page.dart';
import 'package:ethiopian_languages/models/learner_profile.dart';
import 'package:ethiopian_languages/models/app_user.dart';
import 'package:ethiopian_languages/models/course_language.dart';
import 'package:ethiopian_languages/models/language_lesson.dart';
import 'package:ethiopian_languages/screens/courses/course_catalog_screen.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:ethiopian_languages/widgets/language_flag.dart';
import 'package:provider/provider.dart';
import '../ResourcePage/resourcedownloading.dart';
import '../translator/translator_ui.dart';
import 'RLSW/Reading.dart';
import 'RLSW/Listening.dart';
import 'RLSW/Speaking.dart';
import 'RLSW/writing.dart';
import 'package:path/path.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  final AppUser user;
  final ColorScheme dync;

  const ProfilePage({
    required this.user,
    required this.dync,
  });

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with WidgetsBindingObserver {
  bool _isSendingVerification = false;
  bool _isSigningOut = false;

  late AppUser _currentUser;
  int _index_body = 0;
  late var lang;

  //dropdown
  List<CoolDropdownItem<String>> dropdownItemList = [];

  List<List> pokemons = [
    [" ", "am", "ET", ""]
  ];

  List<CoolDropdownItem<String>> pokemonDropdownItems = [];
  final pokemonDropdownController = DropdownController();
  final listDropdownController = DropdownController();

  late List progress_list;

  //activity

  @override
  void initState() {
    var box = Hive.box("LocalDB");
    final storedLang = box.get("Lang");
    int n = box.get("current_lang") is int ? box.get("current_lang") as int : 1;

    dynamic selected;
    if (storedLang is Map && storedLang[n.toString()] is Map) {
      selected = (storedLang[n.toString()] as Map)["Selected_lang"];
    }

    const supportedCodes = {"am", "ti", "om", "aa", "so", "en"};
    if (selected is! List ||
        selected.length < 3 ||
        !supportedCodes.contains(selected[1].toString())) {
      selected = ["Amharic", "am", "ET"];
      n = 1;
      box.put("current_lang", 1);
      box.put("course_language", "am");

      if (storedLang is Map) {
        final normalizedLang = Map<String, dynamic>.from(storedLang);
        final firstLanguage = normalizedLang["1"] is Map
            ? Map<String, dynamic>.from(normalizedLang["1"] as Map)
            : <String, dynamic>{};
        selected = [selected[0], selected[1], "ET"];
        firstLanguage["Selected_lang"] = selected;
        normalizedLang["1"] = firstLanguage;
        normalizedLang["count_lang"] = normalizedLang["count_lang"] is int
            ? normalizedLang["count_lang"]
            : 1;
        box.put("Lang", normalizedLang);
      } else {
        box.put("Lang", {
          "1": {"Selected_lang": selected},
          "count_lang": 1,
        });
      }
    }

    selected = [
      selected[0],
      selected[1],
      selected[1].toString() == "en" ? "US" : "ET"
    ];

    if (storedLang is Map) {
      final normalizedLang = Map<String, dynamic>.from(storedLang);
      for (final entry in normalizedLang.entries) {
        if (entry.value is Map) {
          final language = Map<String, dynamic>.from(entry.value as Map);
          final entrySelected = language["Selected_lang"];
          if (entrySelected is List && entrySelected.length >= 2) {
            final code = entrySelected[1].toString();
            language["Selected_lang"] = [
              entrySelected[0],
              code,
              code == "en" ? "US" : "ET"
            ];
            normalizedLang[entry.key.toString()] = language;
          }
        }
      }
      box.put("Lang", normalizedLang);
    }

    lang = selected;
    box.put("course_language", selected[1].toString());
    print(box.get("Lang"));
    final langData = box.get("Lang");
    final count = langData is Map && langData["count_lang"] is int
        ? langData["count_lang"] as int
        : 1;
    for (var i = 1; i <= count; i++) {
      final language = langData is Map && langData[i.toString()] is Map
          ? Map<String, dynamic>.from(langData[i.toString()] as Map)
          : null;
      final entry = language?["Selected_lang"];
      if (entry is! List || entry.length < 2) continue;
      final code = entry[1].toString();
      pokemons.add([
        i,
        code,
        code == "en" ? "US" : "ET",
        entry[0].toString(),
      ]);
    }
    final speakingCode = Hive.box('LocalDB')
        .get('preferred_speaking_language', defaultValue: 'am')
        .toString();
    final knownLanguage = CourseLanguage.byCode(speakingCode);
    pokemons[0][3] = knownLanguage.interfaceText('addLanguage');
    for (var i = 0; i < pokemons.length; i++) {
      pokemonDropdownItems.add(
        CoolDropdownItem<String>(
            label: pokemons[i][3].toString(),
            icon: Container(
              height: 28,
              width: 36,
              alignment: Alignment.center,
              child: pokemons[i][0] == " "
                  ? Icon(Icons.add, color: widget.dync.primary)
                  : LanguageFlag(
                      countryCode: pokemons[i][2].toString(),
                    ),
            ),
            value: pokemons[i][0].toString()),
      );
    }
    progress prag = progress();

    //activity

    progress_list = prag.progress_get();
    _currentUser = widget.user;

    LangAvail.removeWhere((element) => element.toString() == lang.toString());

    super.initState();
  }

  void _addLanguageToProfileMenu(CourseLanguage language) {
    final profile = Hive.box("LocalDB").get("Lang");
    if (profile is! Map) return;

    for (final entry in profile.entries) {
      final selectedLanguage =
          entry.value is Map ? (entry.value as Map)["Selected_lang"] : null;
      if (selectedLanguage is! List ||
          selectedLanguage.length < 2 ||
          selectedLanguage[1].toString() != language.code) {
        continue;
      }

      final index = entry.key.toString();
      if (!pokemons.any((option) => option[0].toString() == index)) {
        final countryCode = language.code == "en" ? "US" : "ET";
        final speakingCode = Hive.box('LocalDB')
            .get('preferred_speaking_language', defaultValue: 'am')
            .toString();
        pokemons.add([
          index,
          language.code,
          countryCode,
          language.localizedName(speakingCode),
        ]);
        pokemonDropdownItems.add(
          CoolDropdownItem<String>(
            label: language.localizedName(
              Hive.box('LocalDB')
                  .get('preferred_speaking_language', defaultValue: 'am')
                  .toString(),
            ),
            icon: Container(
              height: 28,
              width: 36,
              alignment: Alignment.center,
              child: LanguageFlag(countryCode: countryCode),
            ),
            value: index,
          ),
        );
      }
      LangAvail.removeWhere(
        (available) => available[1].toString() == language.code,
      );
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> GridNav = [
      Reading(
        dync: widget.dync,
      ),
      listening(
        dync: widget.dync,
      ),
      Speaking(
        dync: widget.dync,
      ),
      Writing(
        dync: widget.dync,
      ),
      CourseCatalogScreen(
        colorScheme: widget.dync,
        learner: LearnerProfile(
          userId: widget.user.id,
          displayName: widget.user.displayName,
          email: widget.user.email,
        ),
        initialLanguageCode: lang[1].toString(),
        onLanguageChanged: (language) {
          _addLanguageToProfileMenu(language);
          setState(() {
            lang = [
              language.name,
              language.code,
              language.code == 'en' ? 'US' : 'ET',
            ];
          });
        },
        onSpeakingLanguageChanged: (_) {
          setState(() {});
        },
      ),
    ];

    return Scaffold(
        backgroundColor: widget.dync.surface,
        bottomNavigationBar: Container(
          margin: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: widget.dync.surface,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: GNav(
            duration: const Duration(milliseconds: 280),
            tabBorderRadius: 20,
            tabMargin: const EdgeInsets.all(3),
            color: widget.dync.onSurface.withValues(alpha: 0.65),
            tabBackgroundColor: widget.dync.secondary,
            activeColor: widget.dync.onSecondary,
            backgroundColor: widget.dync.surface,
            tabs: [
              GButton(
                icon: Icons.home,
                text: context
                    .watch<AppLanguageController>()
                    .language
                    .interfaceText('learn'),
              ),
              GButton(
                icon: Icons.leaderboard,
                text: context
                    .watch<AppLanguageController>()
                    .language
                    .interfaceText('leaders'),
              ),
              GButton(
                icon: Icons.translate,
                text: context
                    .watch<AppLanguageController>()
                    .language
                    .interfaceText('translate'),
              ),
              GButton(
                icon: Icons.person_outline,
                text: context
                    .watch<AppLanguageController>()
                    .language
                    .interfaceText('profile'),
              ),
            ],
            onTabChange: (value) {
              setState(() {
                print(box.get("Lang"));
                _index_body = value;
              });
            },
          ),
        ),
        body: Stack(
          children: [
            [
              SafeArea(
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  widget.dync.primary,
                                  Color.lerp(
                                        widget.dync.primary,
                                        widget.dync.secondary,
                                        0.22,
                                      ) ??
                                      widget.dync.primary,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: [
                                BoxShadow(
                                  color: widget.dync.primary
                                      .withValues(alpha: 0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 9),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        context
                                            .watch<AppLanguageController>()
                                            .language
                                            .interfaceText('welcomeBack'),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.4,
                                          color: widget.dync.tertiary,
                                        ),
                                      ),
                                      const SizedBox(height: 9),
                                      Text(
                                        _currentUser.displayName
                                                .toString()
                                                .trim()
                                                .isEmpty
                                            ? context
                                                .watch<AppLanguageController>()
                                                .language
                                                .interfaceText('ready')
                                            : '${context.watch<AppLanguageController>().language.interfaceText('hello')}, ${_currentUser.displayName}!',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 23,
                                          fontWeight: FontWeight.bold,
                                          color: widget.dync.onPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      Text(
                                        () {
                                          final speakingCode = box
                                              .get(
                                                'preferred_speaking_language',
                                                defaultValue: 'am',
                                              )
                                              .toString();
                                          final targetCode = box
                                              .get(
                                                'course_language',
                                                defaultValue: 'en',
                                              )
                                              .toString();
                                          final known = CourseLanguage.byCode(
                                              speakingCode);
                                          final target =
                                              CourseLanguage.byCode(targetCode);
                                          final level = IeltsBand.fromStored(
                                            box
                                                .get(
                                                  'target_level',
                                                  defaultValue: '3.0',
                                                )
                                                .toString(),
                                          ).highestLessonLevel;
                                          return '${known.interfaceText('yourCourse')}: ${known.localizedName(speakingCode)} → ${target.localizedName(speakingCode)} · ${level.localizedLabel(speakingCode)}';
                                        }(),
                                        maxLines: 2,
                                        style: TextStyle(
                                          fontSize: 14,
                                          height: 1.3,
                                          color: widget.dync.onPrimary
                                              .withValues(alpha: 0.82),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CoolDropdown(
                                      controller: listDropdownController,
                                      dropdownList: pokemonDropdownItems,
                                      onChange: (dropdownItem) async {
                                        print(dropdownItem);
                                        if (dropdownItem == " ") {
                                          showCupertinoModalPopup(
                                              context: context,
                                              builder: (context) {
                                                return AdditionalLang(
                                                    user: widget.user,
                                                    dync: widget.dync,
                                                    langAvail: LangAvail);
                                              });
                                          listDropdownController.close();
                                        } else {
                                          print(dropdownItem);
                                          ResourceBrain resourcebrain =
                                              ResourceBrain();
                                          await resourcebrain
                                              .additionalangdownloadlang(
                                            int.parse(dropdownItem),
                                          );
                                          if (!mounted) return;
                                          listDropdownController.close();

                                          Navigator.of(context).pushReplacement(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  ResourceDownloading(
                                                user: _currentUser,
                                                dync: widget.dync,
                                              ),
                                            ),
                                          );
                                          // }
                                        }
                                      },
                                      resultOptions: ResultOptions(
                                        width: 150,
                                        render: ResultRender.none,
                                        icon: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            LanguageFlag(
                                              countryCode: lang[2].toString(),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Text(
                                                () {
                                                  final speakingCode = box
                                                      .get(
                                                        'preferred_speaking_language',
                                                        defaultValue: 'am',
                                                      )
                                                      .toString();
                                                  return CourseLanguage.byCode(
                                                    box
                                                        .get(
                                                          'course_language',
                                                          defaultValue: 'en',
                                                        )
                                                        .toString(),
                                                  ).localizedName(speakingCode);
                                                }(),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: widget.dync.onSurface,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      dropdownOptions: DropdownOptions(
                                        width: 190,
                                      ),
                                      dropdownItemOptions: DropdownItemOptions(
                                        textStyle: TextStyle(
                                            color: widget.dync.primary),
                                        render: DropdownItemRender.all,
                                        selectedPadding: EdgeInsets.zero,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        selectedBoxDecoration: BoxDecoration(
                                          color: widget.dync.primaryContainer,
                                          border: Border(
                                            left: BorderSide(
                                              color: widget.dync.primary,
                                              width: 3,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          flex: 1,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(22, 8, 22, 2),
                                child: Text(
                                  context
                                      .watch<AppLanguageController>()
                                      .language
                                      .interfaceText('practice'),
                                  style: TextStyle(
                                    color: widget.dync.onSurface,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: AlignedGridView.count(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 4,
                                  crossAxisSpacing: 4,
                                  itemCount: Gridhead.length,
                                  itemBuilder: (context, index) {
                                    final progress = index <
                                            progress_list.length
                                        ? ((progress_list[index] as num) / 50)
                                            .clamp(0.0, 1.0)
                                            .toDouble()
                                        : 0.0;

                                    return Padding(
                                      padding: const EdgeInsets.all(7),
                                      child: SizedBox(
                                        height: 185,
                                        child: Material(
                                          color: widget.dync.surface,
                                          borderRadius:
                                              BorderRadius.circular(22),
                                          elevation: 1,
                                          shadowColor: Colors.black
                                              .withValues(alpha: 0.08),
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(22),
                                            onTap: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      GridNav[index],
                                                ),
                                              );
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.all(14),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Expanded(
                                                    child: Center(
                                                      child: Image.asset(
                                                        GridIcon[index],
                                                        fit: BoxFit.contain,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          context
                                                              .watch<
                                                                  AppLanguageController>()
                                                              .language
                                                              .interfaceText([
                                                                'reading',
                                                                'listening',
                                                                'speaking',
                                                                'writing',
                                                                'courses',
                                                              ][index]),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            color: widget
                                                                .dync.onSurface,
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),
                                                      Icon(
                                                        Icons.arrow_forward,
                                                        size: 17,
                                                        color: widget
                                                            .dync.secondary,
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 9),
                                                  LinearPercentIndicator(
                                                    animation: true,
                                                    lineHeight: 6,
                                                    padding: EdgeInsets.zero,
                                                    backgroundColor: widget
                                                        .dync.primaryContainer,
                                                    barRadius:
                                                        const Radius.circular(
                                                            20),
                                                    progressColor:
                                                        widget.dync.secondary,
                                                    percent: progress,
                                                  ),
                                                  const SizedBox(height: 5),
                                                  Text(
                                                    '${(progress * 100).round()}% complete',
                                                    style: TextStyle(
                                                      color: widget
                                                          .dync.onSurface
                                                          .withValues(
                                                              alpha: 0.62),
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          flex: 2,
                        )
                      ],
                    )
                  ],
                ),
              ),
              leaderboard(
                dync: widget.dync,
              ),
              TranslatorScreen(dync: widget.dync),
              ImageUploads(
                dync: widget.dync,
                user: widget.user,
                lang: lang[0],
              )
            ][_index_body],
          ],
        )
        // body: bodyList[_index_body],
        );
  }
}

List<String> GridIcon = [
  "assets/reading.png",
  "assets/lis.png",
  "assets/speaking.png",
  "assets/writing.png",
  "assets/reading.png"
];

List<String> Gridhead = [
  "Reading",
  "Listening",
  "Speaking",
  "Writing",
  "Courses"
];

List<String> heading = [
  "Order food, describe people",
  "Introduce yourself,order food and drink",
  "Talk about countries ,ask for directions",
  "Describe belongings ,talk about neighbours"
];

List<dynamic> LangAvail = [
  ["Amharic", "am", "ET"],
  ["Tigrigna", "ti", "ET"],
  ["Afaan Oromo", "om", "ET"],
  ["Afar", "aa", "ET"],
  ["Somali", "so", "ET"],
  ["English", "en", "US"],
];

class ClipPathClass extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0.0, size.height - 30);

    var firstControlPoint = Offset(size.width / 4, size.height);
    var firstPoint = Offset(size.width / 2, size.height);
    path.quadraticBezierTo(firstControlPoint.dx, firstControlPoint.dy,
        firstPoint.dx, firstPoint.dy);

    var secondControlPoint = Offset(size.width - (size.width / 4), size.height);
    var secondPoint = Offset(size.width, size.height - 30);
    path.quadraticBezierTo(secondControlPoint.dx, secondControlPoint.dy,
        secondPoint.dx, secondPoint.dy);

    path.lineTo(size.width, 0.0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
