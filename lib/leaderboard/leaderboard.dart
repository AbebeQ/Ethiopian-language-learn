// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:ethiopian_languages/chatroom/chartui.dart';
import 'package:ethiopian_languages/data/app_api.dart';
import 'package:ethiopian_languages/data/auth_session.dart';
import 'package:ethiopian_languages/models/app_user.dart';

import '../chatroom/activity.dart';
import 'package:provider/provider.dart';
import 'package:ethiopian_languages/models/course_language.dart';

class leaderboard extends StatefulWidget {
  late ColorScheme dync;
  leaderboard({required this.dync, super.key});

  @override
  State<leaderboard> createState() => _leaderboardState();
}

class _leaderboardState extends State<leaderboard> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    print("object");

    online_offline.setstatus(true);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    online_offline.setstatus(false);
  }

  Activity online_offline = Activity();

  AppUser? user = AuthSession.currentUser;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 16,
        ),
        Container(
          child: Center(
              child: Text(
            context
                .watch<AppLanguageController>()
                .language
                .interfaceText('leaderboard'),
            style: TextStyle(
                fontSize: 28,
                color: widget.dync.onSurface,
                fontWeight: FontWeight.bold),
          )),
          height: MediaQuery.of(context).size.height / 12,
        ),
        Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
                future: AppApi.getLeaderboard(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: Text(context
                          .watch<AppLanguageController>()
                          .language
                          .interfaceText('loading')),
                    );
                  }

                  if (!snapshot.hasData) {
                    return Center(
                      child: Text(context
                          .watch<AppLanguageController>()
                          .language
                          .interfaceText('notFound')),
                    );
                  }
                  final udata = snapshot.data!;

                  return ListView.builder(
                      itemCount: udata.length,
                      itemBuilder: (context, index) {
                        return leadcont(
                            status: udata[index]["status"] == true
                                ? (udata[index]["name"]
                                            .toString()
                                            .toLowerCase() ==
                                        user!.displayName
                                            .toLowerCase()
                                            .toString())
                                    ? Colors.transparent
                                    : widget.dync.secondary
                                : Colors.transparent,
                            user: user,
                            name: udata[index]["name"],
                            email: udata[index]["email"]?.toString() ?? '',
                            dync: widget.dync,
                            imageurl: udata[index]['avtar_url'] == null
                                ? ''
                                : AppApi.publicUrl(
                                    udata[index]['avtar_url'].toString(),
                                  ),
                            index: index,
                            shield: rankColors[index < 3 ? index : 3],
                            context: context,
                            rank: udata[index]["leader_board"]);
                      });
                }))
      ],
    );
  }

  List<Color> get rankColors => [
        widget.dync.tertiary,
        widget.dync.outline,
        widget.dync.secondary,
        widget.dync.primary,
      ];
}

GestureDetector leadcont(
    {required AppUser? user,
    required name,
    required String email,
    required ColorScheme dync,
    required imageurl,
    required int index,
    required Color shield,
    required BuildContext context,
    required rank,
    required Color status}) {
  return GestureDetector(
    onTap: () {
      (name.toString().toLowerCase() == user!.displayName.toLowerCase())
          ? {}
          : {
              Navigator.of(context).push(MaterialPageRoute(builder: ((context) {
                return chatUI(
                    reciver: name.toString().toLowerCase(),
                    reciver_name: name,
                    dync: dync);
              })))
            };
    },
    child: Container(
      margin: EdgeInsets.all(8),
      decoration: BoxDecoration(
          color:
              (name.toString().toLowerCase() == user!.displayName.toLowerCase())
                  ? dync.primaryContainer
                  : dync.surface,
          border: Border.all(
              color: (name.toString().toLowerCase() !=
                      user!.displayName.toLowerCase())
                  ? dync.primaryContainer
                  : dync.outline.withValues(alpha: 0.18),
              width: 3),
          borderRadius: BorderRadius.all(Radius.circular(10))),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            index < 3
                ? Container(
                    height: MediaQuery.of(context).size.height / 25,
                    width: MediaQuery.of(context).size.width / 13,
                    child: Icon(
                      Icons.shield,
                      color: shield,
                    ),
                  )
                : Container(
                    height: MediaQuery.of(context).size.height / 25,
                    width: MediaQuery.of(context).size.width / 10,
                    child: Center(
                        child: Text(
                      (index + 1).toString(),
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: dync.primary),
                    )),
                  ),
            Stack(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(50))),
                  child: ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(100)),
                    child: imageurl.toString().isEmpty
                        ? const Icon(Icons.person)
                        : Image.network(
                            imageurl.toString(),
                            headers: AppApi.imageHeaders,
                          ),
                  ),
                ),
                Container(
                  height: 10,
                  width: 10,
                  decoration: BoxDecoration(
                      color: status,
                      borderRadius: BorderRadius.all(Radius.circular(50))),
                )
              ],
            ),
            Container(
              width: MediaQuery.of(context).size.width / 1.6,
              height: MediaQuery.of(context).size.width / 14,
              child: Text(
                name,
                textAlign: TextAlign.left,
                style:
                    TextStyle(color: dync.primary, fontWeight: FontWeight.bold),
              ),
            ),
            Container(
              child: Text(
                rank.toString(),
                textAlign: TextAlign.left,
                style:
                    TextStyle(color: dync.primary, fontWeight: FontWeight.bold),
              ),
            )
          ],
        ),
      ),
    ),
  );
}
