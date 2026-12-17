import 'dart:io';

import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:ask_jimmy/shared/ui/avatars.dart';
import 'package:ask_jimmy/shared/ui/extras.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:image_picker/image_picker.dart';

class SetProfile extends ConsumerStatefulWidget {
  final UserModel user;
  const SetProfile({super.key, required this.user});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SetProfileState();
}

class _SetProfileState extends ConsumerState<SetProfile> {
  late String avatar;

  XFile? avatarFile;
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  @override
  void initState() {
    super.initState();
    avatar = widget.user.avatar;
    _nameController.text = widget.user.name;
    _bioController.text = widget.user.bio;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: appBackButtonX(),
        title: Text('Complete your profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: .center,
          children: [
            const SizedBox(height: 20),
            Align(
              alignment: .center,
              child: Stack(
                children: [
                  if (avatarFile == null)
                    buildUserAvatar(
                      shape: ContinuousRectangleBorder(
                        borderRadius: .circular(37.5),
                      ),
                      user: widget.user,
                      height: 75,
                      width: 75,
                    )
                  else
                    Material(
                      clipBehavior: .hardEdge,

                      shape: ContinuousRectangleBorder(
                        borderRadius: .circular(37.5),
                      ),

                      child: SizedBox(
                        width: 75,
                        height: 75,
                        child: Image.file(File(avatarFile!.path), fit: .cover),
                      ),
                    ),
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Material(
                      clipBehavior: .hardEdge,
                      color: Colors.black.withValues(alpha: 0.5),

                      shape: ContinuousRectangleBorder(
                        borderRadius: .circular(37.5),
                      ),

                      child: InkWell(
                        onTap: () async {
                          avatarFile = await ImagePicker().pickImage(
                            source: .gallery,
                          );
                          if (avatarFile != null) {
                            setState(() {});
                          }
                        },
                        child: Center(
                          child: Icon(
                            avatarFile != null
                                ? HugeIconsStroke.rotate01
                                : HugeIconsStroke.imageAdd02,
                            size: 15,
                            fontWeight: .bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'Enter your name',
                labelText: 'Name',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _bioController,
              decoration: InputDecoration(
                hintText: 'Tell us amazing things about yourself',
                labelText: 'Bio',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
