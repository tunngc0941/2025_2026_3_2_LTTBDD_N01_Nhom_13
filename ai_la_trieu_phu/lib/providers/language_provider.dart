import 'package:flutter/material.dart';

/// Quản lý ngôn ngữ hiện tại của ứng dụng (vi / en).
class LanguageProvider extends ChangeNotifier {
  String _langCode = 'vi';

  String get langCode => _langCode;
  bool get isVietnamese => _langCode == 'vi';

  /// Đổi ngôn ngữ giữa tiếng Việt và tiếng Anh.
  void toggleLanguage() {
    _langCode = _langCode == 'vi' ? 'en' : 'vi';
    notifyListeners();
  }

  /// Đặt ngôn ngữ cụ thể.
  void setLanguage(String code) {
    if (_langCode != code) {
      _langCode = code;
      notifyListeners();
    }
  }
}
