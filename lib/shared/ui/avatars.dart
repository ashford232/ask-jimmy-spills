import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:ask_jimmy/shared/ui/app_cached_image.dart';
import 'package:ask_jimmy/shared/ui/resources.dart';
import 'package:ask_jimmy/shared/utls/extensions.dart';
import 'package:flutter/material.dart';

Widget buildUserAvatar({
  required UserModel user,
  double? width,
  double? height,
  double? borderRadius,
  ShapeBorder? shape,
}) {
  double size = 50;
  final avatarShape =
      shape ??
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          borderRadius ?? (width != null ? (width / 2) : size / 2),
        ),
      );

  if (user.avatar.isNotEmpty) {
    return AppCachedImage(
      url: user.avatar,
      width: width ?? size,
      height: height ?? size,
      shape: avatarShape,
    );
  }

  return Container(
    width: width ?? size,
    height: height ?? size,
    decoration: ShapeDecoration(color: userColor(user.uid), shape: avatarShape),
    child: Center(
      child: Text(
        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: userColor(user.uid).appropriateTextColor,
          fontWeight: FontWeight.bold,
          fontSize: (((width ?? size) + (height ?? size)) / 2) * 0.56,
        ),
      ),
    ),
  );
}
