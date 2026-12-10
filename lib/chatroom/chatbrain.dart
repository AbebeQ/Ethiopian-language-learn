import 'package:ethiopian_languages/data/app_api.dart';

class chatbrain {
  late String reciver;

  chatbrain({required this.reciver});

  void chatroomid() {
    reciver = reciver.toLowerCase();
  }

  void sendmessage(Map<String, dynamic> data) async {
    await AppApi.sendMessage(
      data['Reciver'].toString(),
      data['Message'].toString(),
    );
  }

  Stream<List<Map<String, dynamic>>> recivemessage() {
    return AppApi.watchMessages(reciver);
  }
}
