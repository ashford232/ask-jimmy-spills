import 'package:ask_jimmy/main.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:lite_router/lite_router.dart';

Widget appBackButton({VoidCallback? onPressed, Color? color}) {
  final context = router.navigatorKey.currentContext;
  if (context == null) {
    return CupertinoButton(
      onPressed:
          onPressed ??
          () {
            if (context?.canPop() == true) {
              context?.back();
            }
          },
      child: Icon(
        HugeIconsSolid.arrowLeft02,
        color: color,
        size: 25,
        fontWeight: FontWeight.bold,
      ),
    );
  }
  return CupertinoButton(
    onPressed:
        onPressed ??
        () {
          if (context.canPop() == true) {
            context.back();
          }
        },
    child: Icon(
      HugeIconsSolid.arrowLeft02,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      size: 25,
      fontWeight: FontWeight.bold,
    ),
  );
}

Widget appBackButtonX({VoidCallback? onPressed, Color? color}) {
  final context = router.navigatorKey.currentContext;
  if (context == null) {
    return CupertinoButton(
      onPressed:
          onPressed ??
          () {
            if (context?.canPop() == true) {
              context?.back();
            }
          },
      child: Icon(
        HugeIconsSolid.cancel01,
        color: color,
        size: 25,
        fontWeight: FontWeight.bold,
      ),
    );
  }
  return CupertinoButton(
    onPressed:
        onPressed ??
        () {
          if (context.canPop() == true) {
            context.back();
          }
        },
    child: Icon(
      HugeIconsSolid.cancel01,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      size: 25,
      fontWeight: FontWeight.bold,
    ),
  );
}

Widget appIconButton({
  VoidCallback? onPressed,
  Color? color,
  double? size,
  FontWeight? fontWeight,
  required IconData icon,
  ValueKey? key
}) {
  final context = router.navigatorKey.currentContext;
  if (context == null) {
    return CupertinoButton(
      key: key,
      padding: EdgeInsets.zero,

      onPressed: onPressed,
      child: Icon(
        icon,
        color: color,
        size: size ?? 25,
        fontWeight: fontWeight ?? FontWeight.bold,
      ),
    );
  }
  return CupertinoButton(
    padding: EdgeInsets.zero,
    sizeStyle: .small,
    onPressed: onPressed,
    child: Icon(
      weight: 1,
      icon,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      size: size ?? 20,
      fontWeight: fontWeight ?? FontWeight.w900,
    ),
  );
}
