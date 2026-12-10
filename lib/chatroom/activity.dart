import 'package:ethiopian_languages/data/app_api.dart';

class Activity {
  void setstatus(bool status) {
    AppApi.setPresence(status);
  }
}
