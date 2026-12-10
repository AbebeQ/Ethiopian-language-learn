import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:ethiopian_languages/ResourcePage/Resource.dart';
import 'package:ethiopian_languages/ResourcePage/resourcedownloading.dart';
import 'package:ethiopian_languages/admin/inshome.dart';
import 'package:ethiopian_languages/screens/profile_page.dart';
import 'package:ethiopian_languages/screens/register_page.dart';
import 'package:ethiopian_languages/data/auth_api.dart';
import 'package:ethiopian_languages/data/auth_session.dart';
import 'package:ethiopian_languages/models/app_user.dart';
import 'package:ethiopian_languages/utils/validator.dart';
import 'package:translator/translator.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:ethiopian_languages/models/course_language.dart';

class LoginPage extends StatefulWidget {
  late ColorScheme dync;
  final VoidCallback? onBack;

  LoginPage({required this.dync, this.onBack});
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailTextController = TextEditingController();
  final _passwordTextController = TextEditingController();

  final _focusEmail = FocusNode();
  final _focusPassword = FocusNode();

  bool _isProcessing = false;

  Future<void> displayMessage(String message) async {
    await showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(message),
            ));
  }

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final user = await AuthSession.restore();
    if (user != null) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => ResourceDownloading(
            user: user,
            dync: widget.dync,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _focusEmail.unfocus();
        _focusPassword.unfocus();
      },
      child: Scaffold(
        backgroundColor: widget.dync.surface,
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(left: 0, right: 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                tophead(
                  context,
                  widget.dync.primary,
                  onBack:
                      widget.onBack ?? () => Navigator.of(context).maybePop(),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height / 18,
                ),
                formfield(context)
              ],
            ),
          ),
        ),
      ),
    );
  }

  Form formfield(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: <Widget>[
          Container(
            margin: EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: widget.dync.surface,
                border: Border.all(
                    color: widget.dync.outline.withValues(alpha: 0.35)),
                borderRadius: BorderRadius.all(Radius.circular(16))),
            child: TextFormField(
              controller: _emailTextController,
              focusNode: _focusEmail,
              validator: (value) => Validator.validateEmail(
                email: value,
              ),
              decoration: InputDecoration(
                  contentPadding: EdgeInsets.only(left: 15),
                  hintText: context
                      .watch<AppLanguageController>()
                      .language
                      .interfaceText('enterEmail'),
                  hintStyle:
                      TextStyle(fontSize: 16, color: widget.dync.primary),
                  focusedBorder: InputBorder.none,
                  border: InputBorder.none),
              style: TextStyle(color: widget.dync.onSurface),
            ),
          ),
          SizedBox(height: 8.0),
          Container(
            margin: EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: widget.dync.surface,
                border: Border.all(
                    color: widget.dync.outline.withValues(alpha: 0.35)),
                borderRadius: BorderRadius.all(Radius.circular(16))),
            child: TextFormField(
              controller: _passwordTextController,
              focusNode: _focusPassword,
              obscureText: true,
              validator: (value) => Validator.validatePassword(
                password: value,
              ),
              decoration: InputDecoration(
                  contentPadding: EdgeInsets.only(left: 15),
                  hintStyle:
                      TextStyle(fontSize: 16, color: widget.dync.primary),
                  hintText: context
                      .watch<AppLanguageController>()
                      .language
                      .interfaceText('password'),
                  focusedBorder: InputBorder.none,
                  border: InputBorder.none),
              style: TextStyle(color: widget.dync.onSurface),
            ),
          ),
          SizedBox(height: 24.0),
          _isProcessing
              ? CircularProgressIndicator()
              : Row(
                  children: [
                    Expanded(child: signinbutton(context)),
                  ],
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
                  .interfaceText('noAccount')),
              GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => RegisterPage(
                          dync: widget.dync,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    context
                        .watch<AppLanguageController>()
                        .language
                        .interfaceText('register'),
                    style: TextStyle(color: widget.dync.secondary),
                  )),
            ],
          ),
          SizedBox(
            height: 2,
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
                        builder: (context) => InsHome(
                          dync: widget.dync,
                        ),
                      ),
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
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height / 6,
          ),
        ],
      ),
    );
  }

  GestureDetector signinbutton(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        _focusEmail.unfocus();
        _focusPassword.unfocus();

        if (_formKey.currentState!.validate()) {
          setState(() {
            _isProcessing = true;
          });

          try {
            final user = await AuthApi.login(
              email: _emailTextController.text,
              password: _passwordTextController.text,
            );
            ResourceBrain resourceBrain = ResourceBrain();
            await resourceBrain.initaldownloadlang();
            if (!mounted) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => ResourceDownloading(
                  user: user,
                  dync: widget.dync,
                ),
              ),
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
        width: 100,
        child: Center(
          child: Text(
            context
                .watch<AppLanguageController>()
                .language
                .interfaceText('login'),
            style: TextStyle(color: widget.dync.onSecondary),
          ),
        ),
      ),
    );
  }
}

Container tophead(BuildContext context, col, {required VoidCallback onBack}) {
  return Container(
    height: MediaQuery.of(context).size.height / 2.8,
    width: double.infinity,
    color: col,
    alignment: Alignment.center,
    child: Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Image.asset(
            'assets/images/Vibrant Ethiopian Language Learning logo.png',
            fit: BoxFit.contain,
          ),
        ),
        Positioned(
          left: 8,
          top: 0,
          child: SafeArea(
            child: IconButton(
              tooltip: 'Back',
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
        ),
      ],
    ),
  );
}

// signinbutton(context),

Future<void> _showToast(BuildContext context) async {
  final scaffold = ScaffoldMessenger.of(context);
  scaffold.showSnackBar(
    SnackBar(
      content: const Text('Added to favorite'),
      action: SnackBarAction(
          label: 'UNDO', onPressed: scaffold.hideCurrentSnackBar),
    ),
  );
}
