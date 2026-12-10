import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ethiopian_languages/data/auth_session.dart';
import 'package:ethiopian_languages/models/app_user.dart';
import 'package:line_icons/line_icons.dart';
import 'package:ethiopian_languages/data/app_api.dart';
import 'package:ethiopian_languages/screens/login_page.dart';
import 'package:provider/provider.dart';
import 'package:ethiopian_languages/models/course_language.dart';

class ImageUploads extends StatefulWidget {
  late ColorScheme dync;
  late final AppUser user;
  late var lang;

  ImageUploads(
      {Key? key, required this.dync, required this.user, required this.lang})
      : super(key: key);

  @override
  _ImageUploadsState createState() => _ImageUploadsState();
}

class _ImageUploadsState extends State<ImageUploads> {
  File? _photo;
  final ImagePicker _picker = ImagePicker();
  bool _isSendingVerification = false;
  bool _isSigningOut = false;

  Future imgFromGallery() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 75,
    );

    setState(() {
      if (pickedFile != null) {
        _photo = File(pickedFile.path);
        uploadFile();
      } else {
        print('No image selected.');
      }
    });
  }

  Future imgFromCamera() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 75,
    );

    setState(() {
      if (pickedFile != null) {
        _photo = File(pickedFile.path);
        uploadFile();
      } else {
        print('No image selected.');
      }
    });
  }

  Future uploadFile() async {
    if (_photo == null) return;
    try {
      final extension = _photo!.path.toLowerCase().split('.').last;
      final contentType = extension == 'png' ? 'image/png' : 'image/jpeg';
      final encoded = base64Encode(await _photo!.readAsBytes());
      final avatarUrl = await AppApi.uploadAvatar(encoded, contentType);
      if (avatarUrl == null) throw StateError('Could not upload profile photo');
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Profile photo upload failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.dync.surface,
      body: Container(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            SizedBox(
              height: 80,
            ),
            Stack(
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: GestureDetector(
                      onTap: () {
                        _showPicker(context);
                      },
                      child: FutureBuilder(
                          future: AppApi.getProfile(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Center(child: Text("Loading .."));
                            }

                            if (!snapshot.hasData) {
                              return Text("Error ..");
                            }

                            final data = snapshot.data;

                            return data?['avtar_url'] != null
                                ? Container(
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(100)),
                                        child: Image.network(
                                          AppApi.publicUrl(data!['avtar_url']),
                                          headers: AppApi.imageHeaders,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    height:
                                        MediaQuery.of(context).size.height / 6,
                                    width:
                                        MediaQuery.of(context).size.height / 6,
                                  )
                                : Container(
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: ClipRRect(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(100)),
                                          child: Container(
                                              color:
                                                  widget.dync.primaryContainer,
                                              child: Icon(Icons.camera_alt))),
                                    ),
                                    height:
                                        MediaQuery.of(context).size.height / 6,
                                    width:
                                        MediaQuery.of(context).size.height / 6,
                                  );
                          })),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      _showPicker(context);
                    },
                    child: Container(
                      width: 35,
                      height: 35,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: widget.dync.primaryContainer,
                      ),
                      child: Icon(
                        LineIcons.alternatePencil,
                        color: widget.dync.onPrimaryContainer,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 10,
            ),
            Text(
              widget.user.displayName.toString(),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              widget.user.email.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(
              height: 10,
            ),
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: () {
                  //
                },
                // onPressed: () => Get.to(() => const UpdateProfileScreen()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.dync.primaryContainer,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  context
                      .watch<AppLanguageController>()
                      .language
                      .interfaceText('editProfile'),
                  style: TextStyle(
                    color: widget.dync.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 30,
            ),
            const Divider(),
            ProfileTile(
              dync: widget.dync,
              title: context
                  .watch<AppLanguageController>()
                  .language
                  .interfaceText('settings'),
              icon: LineIcons.cog,
              onPress: () {},
              endIcon: true,
            ),
            ProfileTile(
              dync: widget.dync,
              title: context
                  .watch<AppLanguageController>()
                  .language
                  .interfaceText('billing'),
              icon: LineIcons.wallet,
              onPress: () {},
              endIcon: true,
            ),
            ProfileTile(
              dync: widget.dync,
              title: context
                  .watch<AppLanguageController>()
                  .language
                  .interfaceText('certification'),
              icon: LineIcons.certificate,
              onPress: () {},
              endIcon: true,
            ),
            const Divider(),
            ProfileTile(
              dync: widget.dync,
              title: context
                  .watch<AppLanguageController>()
                  .language
                  .interfaceText('information'),
              icon: LineIcons.info,
              onPress: () {},
              endIcon: true,
            ),
            ProfileTile(
              dync: widget.dync,
              title: context
                  .watch<AppLanguageController>()
                  .language
                  .interfaceText('logout'),
              icon: LineIcons.alternateSignIn,
              onPress: () {},
              endIcon: false,
              textcolor: Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  void _showPicker(context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return SafeArea(
            child: Container(
              child: new Wrap(
                children: <Widget>[
                  new ListTile(
                      leading: new Icon(Icons.photo_library),
                      title: new Text('Gallery'),
                      onTap: () {
                        imgFromGallery();
                        Navigator.of(context).pop();
                      }),
                  new ListTile(
                    leading: new Icon(Icons.photo_camera),
                    title: new Text('Camera'),
                    onTap: () {
                      imgFromCamera();
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
          );
        });
  }
}

class ProfileTile extends StatelessWidget {
  const ProfileTile({
    required this.title,
    required this.icon,
    required this.onPress,
    required this.dync,
    this.endIcon = true,
    this.textcolor,
    super.key,
  });

  final String title;
  final IconData icon;
  final VoidCallback onPress;
  final bool endIcon;
  final Color? textcolor;
  final ColorScheme dync;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: this.dync.primaryContainer,
        ),
        child: Icon(
          icon,
          color: this.dync.primary,
        ),
      ),
      title: GestureDetector(
        onTap: () async {
          textcolor == null
              ? {}
              : {
                  await AuthSession.clear(),

                  // box.deleteFromDisk(),

                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => LoginPage(
                        dync: this.dync,
                      ),
                    ),
                  )
                };
        },
        child: Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.apply(
                color: textcolor == null ? this.dync.onSurface : textcolor,
              ),
        ),
      ),
      trailing: endIcon
          ? Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: this.dync.primaryContainer,
              ),
              child: Icon(
                LineIcons.angleRight,
                color: this.dync.primary,
              ),
            )
          : null,
    );
  }
}
