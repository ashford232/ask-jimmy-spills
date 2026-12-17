import 'package:flutter/material.dart';

const List<Color> _userColors = [
  Color(0xFF64748B), // Slate
  Color(0xFF0D9488), // Teal
  Color(0xFF2563EB), // Blue
  Color(0xFF7C3AED), // Violet
  Color(0xFFDB2777), // Pink
  Color(0xFFCA8A04), // Amber
  Color(0xFFEA580C), // Orange
  Color(0xFF059669), // Emerald
  Color(0xFF6366F1), // Indigo
  Color(0xFF475569), // Gray
];

Color userColor(String id) {
  var hash = 0;

  for (final unit in id.codeUnits) {
    hash = (hash * 31 + unit) & 0x7FFFFFFF;
  }

  return _userColors[hash % _userColors.length];
}

