import 'package:flutter/material.dart';

class UILoader {
  const UILoader();
  Widget loader({double? size, double? strokeWidth, Color? color}) {
    return SizedBox(
      width: size ?? 20,
      height: size ?? 20,
      child: CircularProgressIndicator(
        strokeCap: .round,
        strokeWidth: strokeWidth ?? 4,
        color: color,
      ),
    );
  }
}
