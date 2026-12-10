import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ethiopian_languages/learning/speakinglearning.dart';
import 'package:ethiopian_languages/progress_brain.dart/progress.dart';
import 'package:provider/provider.dart';
import 'package:ethiopian_languages/models/course_language.dart';

class Speaking extends StatefulWidget {
  late ColorScheme dync;
  Speaking({required this.dync, super.key});

  @override
  State<Speaking> createState() => _SpeakingState();
}

class _SpeakingState extends State<Speaking> {
  List<String> speakingcatg = [];
  progress prog = progress();

  @override
  void initState() {
    // TODO: implement initState
    var box = Hive.box("LocalDB");
    Map Speaking = box.get("SPEAKING");
    Speaking.forEach((key, value) {
      speakingcatg.add(key);
    });

    super.initState();
  }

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
                      .interfaceText('speaking'),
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
                itemCount: speakingcatg.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      !(index <= prog.progress_get()[2])
                          ? {}
                          : Navigator.of(context)
                              .pushReplacement(MaterialPageRoute(
                                  builder: (context) => SpeakingLearning(
                                        cat: speakingcatg[index],
                                        dync: widget.dync,
                                      )));
                    },
                    child: (index <= prog.progress_get()[2])
                        ? Container(
                            margin: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                color: widget.dync.primaryContainer,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10))),
                            width: double.infinity,
                            height: MediaQuery.of(context).size.height / 10,
                            child: Center(
                              child: Text(
                                speakingcatg[index],
                                style: TextStyle(
                                    color: widget.dync.onPrimaryContainer,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold),
                              ),
                            ))
                        : Stack(
                            children: [
                              Container(
                                  margin: EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                      color: widget.dync.primaryContainer,
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(10))),
                                  width: double.infinity,
                                  height:
                                      MediaQuery.of(context).size.height / 10,
                                  child: Center(
                                    child: Text(
                                      speakingcatg[index],
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: widget.dync.onPrimaryContainer,
                                          fontSize: 18),
                                    ),
                                  )),
                              Opacity(
                                opacity: 0.8,
                                child: Container(
                                    margin: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        color: widget.dync.primaryContainer,
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10))),
                                    width: double.infinity,
                                    height:
                                        MediaQuery.of(context).size.height / 10,
                                    child: Center(child: Icon(Icons.lock))),
                              ),
                            ],
                          ),
                  );
                }),
          ),
        ],
      ),
    );
  }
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
