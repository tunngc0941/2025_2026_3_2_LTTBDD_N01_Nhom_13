import 'package:flutter/material.dart';

/// Quản lý ngôn ngữ hiện tại của ứng dụng (vi / en).
class LanguageProvider extends ChangeNotifier {
  static const String vietnamese = 'vi';
  static const String english = 'en';

  String _langCode = vietnamese;


  // ================= GETTERS =================

  String get langCode => _langCode;

  bool get isVietnamese => _langCode == vietnamese;



  // ================= ACTIONS =================

  /// Đổi ngôn ngữ giữa tiếng Việt và tiếng Anh.
  void toggleLanguage() {
    setLanguage(
      isVietnamese ? english : vietnamese,
    );
  }


  /// Đặt ngôn ngữ cụ thể.
  void setLanguage(String code) {

    if (_langCode == code) {
      return;
    }


    _langCode = code;

    notifyListeners();
  }
}