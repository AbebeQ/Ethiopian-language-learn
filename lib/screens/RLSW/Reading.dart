import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:ethiopian_languages/learning/progress.dart';
import 'package:ethiopian_languages/progress_brain.dart/progress.dart';
import 'package:ethiopian_languages/models/course_language.dart';
import 'package:provider/provider.dart';

class Reading extends StatefulWidget {
  late ColorScheme dync;
  Reading({required this.dync, super.key});

  @override
  State<Reading> createState() => _ReadingState();
}

class _ReadingState extends State<Reading> {
  progress prog = progress();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.dync.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipPath(
            clipper: TopheadCLipper(),
            child: Container(
              child: Center(
                child: Text(
                  context
                      .watch<AppLanguageController>()
                      .language
                      .interfaceText('reading'),
                  style: TextStyle(
                      color: widget.dync.onPrimary,
                      fontSize: 34,
                      fontWeight: FontWeight.bold),
                ),
              ),
              color: widget.dync.primary,
              height: MediaQuery.of(context).size.height / 3.5,
            ),
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height / 1.5,
            child: ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final progressValue = prog.progress_get()[0] as num;
                  final isUnlocked = index <= 1 || index <= progressValue / 6;

                  return GestureDetector(
                    onTap: isUnlocked
                        ? () {
                            Navigator.of(context).push(MaterialPageRoute(
                                builder: (context) => IndProgress(
                                      data: categories[index],
                                      dync: widget.dync,
                                    )));
                          }
                        : null,
                    child: !isUnlocked
                        ? Stack(
                            children: [
                              Container(
                                  margin: EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                      color: widget.dync.primaryContainer,
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(30))),
                                  width: double.infinity,
                                  height:
                                      MediaQuery.of(context).size.height / 10,
                                  child: Center(
                                    child: Text(
                                      _categoryLabel(
                                          context, categories[index]),
                                      style: TextStyle(
                                          color: widget.dync.onPrimaryContainer,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 17),
                                    ),
                                  )),
                              Opacity(
                                opacity: 0.9,
                                child: Container(
                                    margin: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        color: widget.dync.surface,
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10))),
                                    width: double.infinity,
                                    height:
                                        MediaQuery.of(context).size.height / 10,
                                    child: Center(child: Icon(Icons.lock))),
                              ),
                            ],
                          )
                        : Container(
                            margin: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                color: widget.dync.surface,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10))),
                            width: double.infinity,
                            height: MediaQuery.of(context).size.height / 10,
                            child: Center(
                              child: Text(
                                _categoryLabel(context, categories[index]),
                                style: TextStyle(
                                    color: widget.dync.onSurface,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20),
                              ),
                            )),
                  );
                }),
          ),
        ],
      ),
    );
  }
}

String _categoryLabel(BuildContext context, String category) {
  final language = context.watch<AppLanguageController>().language;
  return switch (category) {
    'Introduction/learning the alphabet' => language.interfaceText('alphabet'),
    'Vocabulary' => language.interfaceText('vocabulary'),
    'Phrases and Expressions' => language.interfaceText('phrases'),
    'Grammar' => language.interfaceText('grammar'),
    'Dialogues and Conversations' => language.interfaceText('dialogues'),
    'Cultural Insights' => language.interfaceText('culture'),
    _ => category,
  };
}

class TopheadCLipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = new Path();

    path.lineTo(0.0, size.height - 40);

    path.quadraticBezierTo(
        size.width / 4, size.height - 80, size.width / 2, size.height - 40);

    path.quadraticBezierTo(size.width - (size.width / 4), size.height,
        size.width, size.height - 40);

    path.lineTo(size.width, 0.0);

    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return true; //if new instance have different instance than old instance
    //then you must return true;
  }
}

List<String> categories = [
  "Introduction / Learning the alphabet",
  "Vocabulary",
  "Phrases and Expressions",
  "Grammar",
  "Dialogues and Conversations",
  "Cultural Insights",
];
