import 'package:flutter/material.dart';

class TextOverlay {
  final String text;
  final Offset position;
  final String fontFamily;
  final double fontSize;
  final Color color;
  final FontWeight fontWeight;
  final bool isItalic;

  TextOverlay({
    required this.text,
    required this.position,
    required this.fontFamily,
    required this.fontSize,
    required this.color,
    required this.fontWeight,
    required this.isItalic,
  });

  TextOverlay copyWith({
    String? text,
    Offset? position,
    String? fontFamily,
    double? fontSize,
    Color? color,
    FontWeight? fontWeight,
    bool? isItalic,
  }) {
    return TextOverlay(
      text: text ?? this.text,
      position: position ?? this.position,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      color: color ?? this.color,
      fontWeight: fontWeight ?? this.fontWeight,
      isItalic: isItalic ?? this.isItalic,
    );
  }
}
