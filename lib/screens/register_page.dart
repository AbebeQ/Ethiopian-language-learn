import 'package:flutter/material.dart';
import 'package:ethiopian_languages/admin/insregister.dart';
import 'package:ethiopian_languages/ResourcePage/Resource.dart';
import 'package:ethiopian_languages/ResourcePage/resourcedownloading.dart';
import 'package:ethiopian_languages/screens/login_page.dart';
import 'package:ethiopian_languages/data/auth_api.dart';
import 'package:ethiopian_languages/models/course_language.dart';
import 'package:ethiopian_languages/utils/validator.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

class RegisterPage extends StatefulWidget {
  late ColorScheme dync;
  RegisterPage({required this.dync});
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _registerFormKey = GlobalKey<FormState>();

  final _nameTextController = TextEditingController();
  final _emailTextController = TextEditingController();
  final _passwordTextController = TextEditingController();
  final _legacyCodeController = TextEditingController();

  final _focusName = FocusNode();
  final _focusEmail = FocusNode();
  final _focusPassword = FocusNode();

  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _focusName.unfocus();
        _focusEmail.unfocus();
        _focusPassword.unfocus();
      },
      child: Scaffold(
        backgroundColor: widget.dync.surface,
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(0.0),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  tophead(context),
                  SizedBox(
                    height: MediaQuery.of(context).size.height / 18,
                  ),
                  Form(
                    key: _registerFormKey,
                    child: Column(
                      children: <Widget>[
                        Container(
                          margin: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: widget.dync.surface,
                              border: Border.all(
                                  color: widget.dync.outline
                                      .withValues(alpha: 0.35)),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(16))),
                          child: TextFormField(
                            controller: _nameTextController,
                            focusNode: _focusName,
                            decoration: InputDecoration(
                                contentPadding: EdgeInsets.only(left: 15),
                                hintText: "Pick an username",
                                hintStyle: TextStyle(
                                    fontSize: 16, color: widget.dync.primary),
                                focusedBorder: InputBorder.none,
                                border: InputBorder.none),
                            style: TextStyle(color: widget.dync.onSurface),
                          ),
                        ),
                        SizedBox(height: 16.0),
                        Container(
                          margin: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: widget.dync.surface,
                              border: Border.all(
                                  color: widget.dync.outline
                                      .withValues(alpha: 0.35)),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(16))),
                          child: TextFormField(
                            controller: _emailTextController,
                            focusNode: _focusEmail,
                            validator: (value) => Validator.validateEmail(
                              email: value,
                            ),
                            decoration: InputDecoration(
                                contentPadding: EdgeInsets.only(left: 15),
                                hintText: "Enter your email id",
                                hintStyle: TextStyle(
                                    fontSize: 16, color: widget.dync.primary),
                                focusedBorder: InputBorder.none,
                                border: InputBorder.none),
                            style: TextStyle(color: widget.dync.onSurface),
                          ),
                        ),
                        SizedBox(height: 16.0),
                        Container(
                          margin: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: widget.dync.surface,
                              border: Border.all(
                                  color: widget.dync.outline
                                      .withValues(alpha: 0.35)),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(16))),
                          child: TextFormField(
                            controller: _passwordTextController,
                            focusNode: _focusPassword,
                            obscureText: true,
                            validator: (value) => Validator.validatePassword(
                              password: value,
                            ),
                            decoration: InputDecoration(
                                contentPadding: EdgeInsets.only(left: 15),
                                hintStyle: TextStyle(
                                    fontSize: 16, color: widget.dync.primary),
                                hintText: "Enter a password",
                                focusedBorder: InputBorder.none,
                                border: InputBorder.none),
                            style: TextStyle(color: widget.dync.onSurface),
                          ),
                        ),
                        SizedBox(height: 16.0),
                        Container(
                          margin: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: widget.dync.surface,
                              border: Border.all(
                                  color: widget.dync.outline
                                      .withValues(alpha: 0.35)),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(16))),
                          child: TextFormField(
                            controller: _legacyCodeController,
                            decoration: InputDecoration(
                                contentPadding: EdgeInsets.only(left: 15),
                                hintText: "Legacy profile code (optional)",
                                hintStyle: TextStyle(
                                    fontSize: 16, color: widget.dync.primary),
                                focusedBorder: InputBorder.none,
                                border: InputBorder.none),
                            style: TextStyle(color: widget.dync.onSurface),
                          ),
                        ),
                        SizedBox(height: 32.0),
                        _isProcessing
                            ? CircularProgressIndicator()
                            : Row(
                                children: [
                                  Expanded(
                                    child: signupbutton(context),
                                  ),
                                ],
                              )
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(context
                          .watch<AppLanguageController>()
                          .language
                          .interfaceText('alreadyAccount')),
                      GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => LoginPage(
                                  dync: widget.dync,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            context
                                .watch<AppLanguageController>()
                                .language
                                .interfaceText('login'),
                            style: TextStyle(color: widget.dync.secondary),
                          )),
                    ],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(context
                          .watch<AppLanguageController>()
                          .language
                          .interfaceText('instructorLogin')),
                      GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (context) => RegisterInstructor()),
                            );
                          },
                          child: Text(
                            context
                                .watch<AppLanguageController>()
                                .language
                                .interfaceText('clickHere'),
                            style: TextStyle(color: widget.dync.secondary),
                          )),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  GestureDetector signupbutton(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        setState(() {
          _isProcessing = true;
        });

        if (_registerFormKey.currentState!.validate()) {
          try {
            final user = await AuthApi.register(
              name: _nameTextController.text,
              email: _emailTextController.text,
              password: _passwordTextController.text,
              legacyClaimCode: _legacyCodeController.text.trim(),
            );
            final box = Hive.box('LocalDB');
            final languageCode =
                box.get('course_language', defaultValue: 'am').toString();
            final language = CourseLanguage.byCode(languageCode);
            final resourceBrain = ResourceBrain();
            await resourceBrain.addUserdetails(
              [
                language.name,
                language.code,
                language.code == 'en' ? 'US' : 'ET',
              ],
              user.email,
            );
            try {
              await resourceBrain.initaldownloadlang();
            } catch (error) {
              debugPrint('Failed to download initial learning content: $error');
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Your account is ready, but learning content could not be downloaded.',
                    ),
                  ),
                );
              }
            }
            if (!mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => ResourceDownloading(
                  user: user,
                  dync: widget.dync,
                ),
              ),
              ModalRoute.withName('/'),
            );
          } catch (error) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content:
                        Text(error.toString().replaceFirst('Exception: ', ''))),
              );
            }
          } finally {
            if (mounted) setState(() => _isProcessing = false);
          }
        }
      },
      child: Container(
        height: MediaQuery.of(context).size.height / 17,
        margin: EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: widget.dync.secondary,
            borderRadius: BorderRadius.all(Radius.circular(16))),
        width: 150,
        child: Center(
          child: Text(
            context
                .watch<AppLanguageController>()
                .language
                .interfaceText('signUp'),
            style: TextStyle(color: widget.dync.onSecondary),
          ),
        ),
      ),
    );
  }

  Container tophead(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height / 2.8,
      width: double.infinity,
      color: widget.dync.primary,
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Image.asset(
          'assets/images/Vibrant Ethiopian Language Learning logo.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
