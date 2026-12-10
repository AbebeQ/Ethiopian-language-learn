import 'package:flutter/material.dart';
import 'package:ethiopian_languages/ResourcePage/Resource.dart';
import 'package:ethiopian_languages/screens/login_page.dart';
import 'package:ethiopian_languages/screens/profile_page.dart';
import 'package:ethiopian_languages/models/app_user.dart';
import 'package:ethiopian_languages/widgets/language_flag.dart';

import '../ResourcePage/resourcedownloading.dart';
import 'package:provider/provider.dart';
import 'package:ethiopian_languages/models/course_language.dart';

class AdditionalLang extends StatefulWidget {
  final AppUser user;
  late ColorScheme dync;
  late List langAvail;

  AdditionalLang(
      {required this.user, required this.dync, required List langAvail});

  @override
  _AdditionalLang createState() => _AdditionalLang();
}

class _AdditionalLang extends State<AdditionalLang> {
  bool _isSendingVerification = false;
  bool _isSigningOut = false;

  late AppUser _currentUser;
  int selected = 0;

  @override
  void initState() {
    _currentUser = widget.user;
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
                  context
                      .watch<AppLanguageController>()
                      .language
                      .interfaceText('whatLearn'),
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
                                      padding: const EdgeInsets.all(8.0),
                                      child: Center(
                                        child: Text(
                                          '${context.watch<AppLanguageController>().language.interfaceText('selectedLanguage')} ${CourseLanguage.byCode(LangAvail[selected][1]).localizedName(context.read<AppLanguageController>().speakingCode)}',
                                          style: TextStyle(
                                              color: widget.dync.onSurface,
                                              fontSize: 15),
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () async {
                                        ResourceBrain resourcebrain =
                                            ResourceBrain();

                                        if (_currentUser != null) {
                                          await resourcebrain.appendlang(
                                              LangAvail[selected],
                                              _currentUser.email.toString(),
                                              _currentUser.displayName
                                                  .toString());

                                          Navigator.of(context).pushReplacement(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  ResourceDownloading(
                                                user: _currentUser,
                                                dync: widget.dync,
                                              ),
                                            ),
                                          );
                                        }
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
                                            context
                                                .watch<AppLanguageController>()
                                                .language
                                                .interfaceText('tapContinue'),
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
                                  CourseLanguage.byCode(LangAvail[index][1])
                                      .localizedName(context
                                          .read<AppLanguageController>()
                                          .speakingCode),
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
