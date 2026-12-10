import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ethiopian_languages/ResourcePage/Resource.dart';
import 'package:ethiopian_languages/screens/login_page.dart';
import 'package:ethiopian_languages/screens/profile_page.dart';
import 'package:ethiopian_languages/data/auth_session.dart';
import 'package:ethiopian_languages/models/app_user.dart';
import 'package:ethiopian_languages/widgets/language_flag.dart';

import '../ResourcePage/resourcedownloading.dart';

class RegisterLang extends StatefulWidget {
  late ColorScheme dync;

  RegisterLang({required this.dync});

  @override
  _RegisterLang createState() => _RegisterLang();
}

class _RegisterLang extends State<RegisterLang> {
  bool _isSendingVerification = false;
  bool _isSigningOut = false;

  late AppUser _currentUser;
  List<dynamic> LangAvail = [
    ["Amharic", "am", "ET"],
    ["Tigrigna", "ti", "ET"],
    ["Afaan Oromo", "om", "ET"],
    ["Afar", "aa", "ET"],
    ["Somali", "so", "ET"],
    ["English", "en", "US"],
  ];

  int selected = 0;

  @override
  void initState() {
    _currentUser = AuthSession.currentUser!;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: widget.dync.surface,
        body: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: EdgeInsets.only(left: 18),
              decoration: BoxDecoration(
                  color: widget.dync.primary,
                  borderRadius: BorderRadius.all(Radius.circular(30))),
              height: MediaQuery.of(context).size.height / 4,
              width: double.infinity,
              child: Center(
                child: Text(
                  "What would you like to learn?",
                  style: TextStyle(fontSize: 27, color: Colors.white),
                ),
              ),
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height / 1.55,
              child: ListView.builder(
                  itemCount: LangAvail.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        print("index");
                        setState(() {
                          selected = index;
                        });
                        showModalBottomSheet(
                            context: context,
                            builder: (context) {
                              return Container(
                                width: double.infinity,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Center(
                                        child: Text(
                                          "You have selected " +
                                              LangAvail[selected][0],
                                          style: TextStyle(
                                              color: widget.dync.onSurface,
                                              fontSize: 15),
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () async {
                                        showCupertinoModalPopup(
                                            context: context,
                                            builder: (context) {
                                              return Container(
                                                  height: MediaQuery.of(context)
                                                      .size
                                                      .height,
                                                  width: double.infinity,
                                                  child: Center(
                                                    child: Container(
                                                        height: 150,
                                                        width: 150,
                                                        child:
                                                            CircularProgressIndicator
                                                                .adaptive()),
                                                  ));
                                            });
                                        ResourceBrain resourcebrain =
                                            ResourceBrain();
                                        await resourcebrain.addUserdetails(
                                            LangAvail[selected],
                                            _currentUser.email.toString());
                                        await resourcebrain
                                            .initaldownloadlang();

                                        Navigator.of(context).pushReplacement(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ResourceDownloading(
                                              user: _currentUser,
                                              dync: widget.dync,
                                            ),
                                          ),
                                        );
                                      },
                                      child: AbsorbPointer(
                                        child: Container(
                                          margin: EdgeInsets.all(10),
                                          padding: EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                              color: widget.dync.secondary,
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(10))),
                                          child: Text(
                                            "Tap to continue",
                                            style: TextStyle(
                                              color: widget.dync.onSecondary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                decoration: BoxDecoration(
                                    color: widget.dync.surface,
                                    borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(20),
                                        topRight: Radius.circular(20))),
                              );
                            });
                      },
                      child: AbsorbPointer(
                        child: Container(
                          padding: EdgeInsets.all(0),
                          decoration: BoxDecoration(
                              color: widget.dync.surface,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(16)),
                              border: Border.all(
                                  width: 1,
                                  color: widget.dync.outline
                                      .withValues(alpha: 0.3))),
                          margin:
                              EdgeInsets.symmetric(horizontal: 50, vertical: 8),
                          height: MediaQuery.of(context).size.height / 15,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: 20,
                              ),
                              Container(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  LangAvail[index][0],
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    color: widget.dync.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 20,
                              ),
                              Container(
                                width: 44,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: widget.dync.primaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: LanguageFlag(
                                  countryCode: LangAvail[index][2].toString(),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
            ),
            SizedBox(
              height: 10,
            ),
          ],
        ));
  }
}
