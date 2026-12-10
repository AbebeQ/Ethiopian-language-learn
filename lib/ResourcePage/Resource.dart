import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:hive/hive.dart';
import 'package:ethiopian_languages/progress_brain.dart/progress.dart';
import 'package:ethiopian_languages/screens/profile_page.dart';
import 'package:lottie/lottie.dart';
import 'package:ethiopian_languages/models/app_user.dart';
import 'package:ethiopian_languages/screens/initallang.dart';

class ResourceDownloading extends StatefulWidget {
  late AppUser user;
  late ColorScheme dync;
  ResourceDownloading({required this.user, required this.dync});

  @override
  State<ResourceDownloading> createState() => _ResourceDownloadingState();
}

class _ResourceDownloadingState extends State<ResourceDownloading> {
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loadFailed = false);
    try {
      final hasProfile = await progress().loadProfile();
      if (!mounted) return;

      if (!hasProfile) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => RegisterLang(dync: widget.dync),
          ),
        );
        return;
      }

      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => ProfilePage(
            user: widget.user,
            dync: widget.dync,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Failed to load user profile: $error');
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
      backgroundColor: widget.dync.surface,
      body: Center(
        child: _loadFailed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Could not load your profile.',
                    style: TextStyle(color: widget.dync.onSurface),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _loadProfile,
                    child: const Text('Retry'),
                  ),
                ],
              )
            : LottieBuilder.asset("assets/animation_llgwflgi.json"),
      ),
    );
  }
}
