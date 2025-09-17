import 'package:flutter/material.dart';

class TextOverlayProvider extends ChangeNotifier {
  String _extractedText = '';

  String get extractedText => _extractedText;

  void setExtractedText(String text) {
    _extractedText = text;
    notifyListeners();
  }
}
