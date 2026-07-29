import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Một mục trong bảng xếp hạng.
class LeaderboardEntry {
  final String name;
  final String prize;
  final int questionReached; // số câu đạt được (1-based)
  final DateTime date;

  const LeaderboardEntry({
    required this.name,
    required this.prize,
    required this.questionReached,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'prize': prize,
    'questionReached': questionReached,
    'date': date.toIso8601String(),
  };

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        name: json['name'] as String,
        prize: json['prize'] as String,
        questionReached: json['questionReached'] as int,
        date: DateTime.parse(json['date'] as String),
      );
}

/// Dịch vụ lưu/đọc bảng xếp hạng từ SharedPreferences.
class LeaderboardService {
  static const String _key = 'leaderboard';
  static const int _maxEntries = 10;

  /// Lấy danh sách top [_maxEntries] kết quả (sắp xếp theo câu cao → thấp).
  Future<List<LeaderboardEntry>> getLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final entries = raw
        .map(
          (s) => LeaderboardEntry.fromJson(
            jsonDecode(s) as Map<String, dynamic>,
          ),
        )
        .toList();
    entries.sort((a, b) => b.questionReached.compareTo(a.questionReached));
    return entries;
  }

  /// Thêm kết quả mới, giữ tối đa [_maxEntries] mục tốt nhất.
  Future<void> addEntry(LeaderboardEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final entries = raw
        .map(
          (s) => LeaderboardEntry.fromJson(
            jsonDecode(s) as Map<String, dynamic>,
          ),
        )
        .toList();

    entries.add(entry);
    entries.sort((a, b) => b.questionReached.compareTo(a.questionReached));

    // Chỉ giữ top 10
    final trimmed = entries.take(_maxEntries).toList();
    final encoded = trimmed.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_key, encoded);
  }

  /// Xóa toàn bộ bảng xếp hạng.
  Future<void> clearLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
