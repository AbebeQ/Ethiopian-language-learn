import 'package:ethiopian_languages/data/app_api.dart';
import 'package:hive/hive.dart';
import 'package:ethiopian_languages/data/auth_session.dart';

class progress {
  var box = Hive.box("LocalDB");

  List progress_get() {
    // print(box.get("Lang")[]);
    List last_prog = box.get("Progress");
    return last_prog;
  }

  void progress_update(pos) {
    List last_prog = box.get("Progress");
    last_prog[pos] += 1;
    box.put("Progress", last_prog);
    this.updateServer();
  }

  void updateServer() {
    List last_prog = box.get("Progress");
    final profile = Map<String, dynamic>.from(box.get("Lang"));
    final currentLang = box.get("current_lang", defaultValue: 1).toString();
    final language = Map<String, dynamic>.from(profile[currentLang] as Map);
    language['Progress'] = last_prog;
    profile[currentLang] = language;
    profile['leader_board'] = (profile['leader_board'] as int? ?? 0) + 1;
    box.put("Lang", profile);
    AppApi.saveProfile(profile);
  }

  Future<bool> loadProfile() async {
    if (AuthSession.currentUser == null) return false;

    final lang = await AppApi.getProfile();
    if (lang == null) return false;

    await box.put("Lang", lang);
    final storedCurrentLang = box.get("current_lang", defaultValue: 1);
    var currentLang = storedCurrentLang is int
        ? storedCurrentLang
        : int.tryParse(storedCurrentLang.toString()) ?? 1;
    if (!lang.containsKey(currentLang.toString())) currentLang = 1;

    final currentLangData = lang[currentLang.toString()];
    if (currentLangData is! Map) return false;

    await box.put("current_lang", currentLang);
    final selectedLanguage = currentLangData['Selected_lang'];
    if (selectedLanguage is List &&
        selectedLanguage.length > 1 &&
        selectedLanguage[1] is String) {
      await box.put("course_language", selectedLanguage[1]);
    }
    await box.put(
      "Progress",
      currentLangData['Progress'] ?? [0, 0, 0, 0],
    );
    return true;
  }
}
