import 'package:hive/hive.dart';
import 'package:translator/translator.dart';
import 'package:ethiopian_languages/data/app_api.dart';
import 'package:ethiopian_languages/data/auth_session.dart';
import 'package:ethiopian_languages/models/app_user.dart';
import 'package:ethiopian_languages/models/course_language.dart';

class ResourceBrain {
  var box = Hive.box("LocalDB");
  GoogleTranslator translator = GoogleTranslator();
  AppUser? get user => AuthSession.currentUser;

  late List<dynamic> Question;

  Future<bool> initaldownloadlang() async {
    if (user == null) return false;

    final langData = await AppApi.getProfile();
    if (langData == null) return false;

    final normalizedLang = Map<String, dynamic>.from(langData);
    final storedIndex = box.get("current_lang");
    var currentIndex = storedIndex is int
        ? storedIndex
        : int.tryParse(storedIndex?.toString() ?? '') ?? 1;
    var profileChanged = false;

    final requestedLearningCode = box.get("course_language");
    if (requestedLearningCode is String &&
        CourseLanguage.supported
            .any((language) => language.code == requestedLearningCode)) {
      int? matchingIndex;
      for (final entry in normalizedLang.entries) {
        final language = entry.value;
        if (language is! Map) continue;
        final selected = language["Selected_lang"];
        if (selected is List &&
            selected.length > 1 &&
            selected[1].toString() == requestedLearningCode) {
          matchingIndex = int.tryParse(entry.key.toString());
          break;
        }
      }

      if (matchingIndex == null) {
        final language = CourseLanguage.byCode(requestedLearningCode);
        var count = int.tryParse(
              normalizedLang["count_lang"]?.toString() ?? '',
            ) ??
            0;
        for (final key in normalizedLang.keys) {
          final index = int.tryParse(key.toString());
          if (index != null && index > count) count = index;
        }
        currentIndex = count + 1;
        normalizedLang[currentIndex.toString()] = {
          "Selected_lang": [
            language.name,
            language.code,
            language.code == "en" ? "US" : "ET",
          ],
          "Progress": [0, 0, 0, 0],
          "name": user?.displayName,
        };
        normalizedLang["count_lang"] = currentIndex;
        profileChanged = true;
      } else {
        currentIndex = matchingIndex;
      }
    }

    final storedSpeakingCode = box.get("preferred_speaking_language");
    if (storedSpeakingCode is String &&
        CourseLanguage.supported
            .any((language) => language.code == storedSpeakingCode) &&
        normalizedLang["preferred_speaking_language"] != storedSpeakingCode) {
      normalizedLang["preferred_speaking_language"] = storedSpeakingCode;
      profileChanged = true;
    }

    var currentEntry = normalizedLang[currentIndex.toString()];
    if (currentEntry is! Map ||
        currentEntry["Selected_lang"] is! List ||
        (currentEntry["Selected_lang"] as List).length < 2) {
      currentIndex = 1;
      currentEntry = normalizedLang["1"];
    }

    final selectedLanguage =
        currentEntry is Map ? currentEntry["Selected_lang"] : null;
    if (selectedLanguage is! List || selectedLanguage.length < 2) {
      await box.put("Data_downloaded", <String, dynamic>{});
      await box.put("SPEAKING", <String, dynamic>{});
      return false;
    }

    if (profileChanged) {
      final saved = await AppApi.saveProfile(normalizedLang);
      if (!saved) {
        throw StateError('Could not save your selected language pair.');
      }
    }

    final languageCode = selectedLanguage[1].toString();
    final language = CourseLanguage.byCode(languageCode);
    if (language.code != languageCode) return false;

    await box.put("Lang", normalizedLang);
    await box.put("current_lang", currentIndex);
    await box.put("count_lang", normalizedLang["count_lang"] ?? 1);
    await box.put("course_language", languageCode);
    final storedTargetLevel =
        normalizedLang["target_level"] ?? normalizedLang["starting_level"];
    if (storedTargetLevel is String) {
      await box.put("target_level", storedTargetLevel);
    } else {
      await box.put("target_level", "3.0");
    }
    final profileSpeakingCode = normalizedLang["preferred_speaking_language"];
    final preferredSpeakingCode = storedSpeakingCode is String &&
            CourseLanguage.supported
                .any((language) => language.code == storedSpeakingCode)
        ? storedSpeakingCode
        : profileSpeakingCode;
    if (preferredSpeakingCode is String &&
        CourseLanguage.supported
            .any((language) => language.code == preferredSpeakingCode)) {
      await box.put("preferred_speaking_language", preferredSpeakingCode);
    }

    final rawLessons = await AppApi.getContent('English_Data');
    final rawSpeaking = await AppApi.getContent('LISTENING');

    if (rawLessons == null || rawSpeaking == null) {
      await box.put("Data_downloaded", <String, dynamic>{});
      await box.put("SPEAKING", <String, dynamic>{});
      return false;
    }

    await box.put("Data_downloaded", rawLessons);
    await box.put("SPEAKING", rawSpeaking);

    for (final entry in rawLessons.entries) {
      if (entry.value is! List) continue;
      final questions = await translatefunction(
        rawLessons,
        entry.key,
        translator,
        selectedLanguage[1],
      );
      await box.put(entry.key.toString(), questions);
    }

    for (final entry in rawSpeaking.entries) {
      if (entry.value is! List) continue;
      final questions = await translatefunction(
        rawSpeaking,
        entry.key,
        translator,
        selectedLanguage[1],
      );
      await box.put(entry.key.toString(), questions);
    }

    return true;
  }

  Future<void> additionalangdownloadlang(int n) async {
    final profile = await AppApi.getProfile();
    final lessons = await AppApi.getContent('English_Data');
    final speaking = await AppApi.getContent('LISTENING');
    if (profile == null || lessons == null || speaking == null) return;
    await box.put("Lang", profile);
    await box.put("count_lang", profile["count_lang"]);
    await box.put("Data_downloaded", lessons);
    await box.put('SPEAKING', speaking);
    var lang = await box.get("Lang")[n.toString()]['Selected_lang'];
    await box.put("current_lang", n);
    await box.put("course_language", lang[1].toString());

    final rawData = Map<dynamic, dynamic>.from(box.get("Data_downloaded"));
    for (final entry in rawData.entries) {
      if (entry.value is! List) continue;
      Question =
          await translatefunction(rawData, entry.key, translator, lang[1]);
      await box.put(entry.key.toString(), Question);
    }

    final speakingData = Map<dynamic, dynamic>.from(box.get("SPEAKING"));
    for (final entry in speakingData.entries) {
      if (entry.value is! List) continue;
      Question = await translatefunction(
        speakingData,
        entry.key,
        translator,
        lang[1],
      );
      await box.put(entry.key.toString(), Question);
    }
  }

  Future<void> addUserdetails(List selectedlang, String email) async {
    final preferredSpeakingCode = box.get("preferred_speaking_language");
    final profile = {
      "1": {
        'Selected_lang': selectedlang,
        'Progress': [0, 0, 0, 0],
        'name': user?.displayName.toString()
      },
      "count_lang": 1,
      "leader_board": 0,
      "target_level": box.get("target_level", defaultValue: "3.0"),
      if (preferredSpeakingCode is String &&
          CourseLanguage.supported
              .any((language) => language.code == preferredSpeakingCode))
        "preferred_speaking_language": preferredSpeakingCode,
    };
    final saved = await AppApi.saveProfile(profile);
    if (!saved) throw StateError('Could not save your learning language.');
    await box.put("Lang", profile);
    await box.put("current_lang", 1);
    await box.put("course_language", selectedlang[1].toString());
  }

  Future appendlang(List selectedlang, String email, String name) async {
    final profile = await AppApi.getProfile() ?? <String, dynamic>{};
    final count = (profile["count_lang"] as int? ?? 0) + 1;
    profile[count.toString()] = {
      'Selected_lang': selectedlang,
      'Progress': [0, 0, 0, 0],
      'name': name
    };
    profile["count_lang"] = count;
    await AppApi.saveProfile(profile);
    await box.put("Lang", profile);
    await box.put("count_lang", count);
    await box.put("current_lang", count);
    await additionalangdownloadlang(count);
  }

  Future<List> translatefunction(RawData, key, translator, tolang) async {
    List TempQuestion = RawData[key];
    for (int i = 0; i < TempQuestion.length; i++) {
      await translator
          .translate(TempQuestion[i], to: tolang.toString())
          .then((value) {
        TempQuestion[i] = value.text;
      });
    }
    return TempQuestion;
  }
}
