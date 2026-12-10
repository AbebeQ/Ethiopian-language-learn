import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:ethiopian_languages/admin/callbbox.dart';

class InsHome extends StatefulWidget {
  late ColorScheme dync;
  InsHome({required this.dync, super.key});

  @override
  State<InsHome> createState() => _InsHomeState();
}

class _InsHomeState extends State<InsHome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.dync.surface,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: widget.dync.surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: GNav(
          duration: const Duration(milliseconds: 280),
          tabBorderRadius: 20,
          tabMargin: const EdgeInsets.all(3),
          color: widget.dync.onSurface.withValues(alpha: 0.65),
          tabBackgroundColor: widget.dync.secondary,
          activeColor: widget.dync.onSecondary,
          backgroundColor: widget.dync.surface,
          tabs: [
            GButton(
              icon: Icons.home,
              text: 'Home',
            ),
            GButton(icon: Icons.mail, text: 'Messages'),
            GButton(
              icon: Icons.settings,
              text: 'Settings',
            ),
          ],
          onTabChange: (value) {
            setState(() {});
          },
        ),
      ),
      body: callbox(
        dync: widget.dync,
      ),
    );
  }
}
