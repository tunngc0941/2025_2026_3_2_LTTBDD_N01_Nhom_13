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

  factory LeaderboardEntry.fromJson(
    Map<String, dynamic> json,
  ) => LeaderboardEntry(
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

  List<LeaderboardEntry> _demoEntries() => [
    LeaderboardEntry(
      name: 'Messi',
      prize: '15.000.000.000 đ',
      questionReached: 15,
      date: DateTime(2026, 8, 1, 10, 0),
    ),
    LeaderboardEntry(
      name: 'Mbappe',
      prize: '5.000.000.000 đ',
      questionReached: 14,
      date: DateTime(2026, 8, 1, 11, 10),
    ),
    LeaderboardEntry(
      name: 'Ronaldo',
      prize: '0 đ',
      questionReached: 1,
      date: DateTime(2026, 8, 1, 12, 20),
    ),
  ];

  /// Lấy danh sách top [_maxEntries] kết quả (sắp xếp theo câu cao → thấp).
  Future<List<LeaderboardEntry>> getLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];

    if (raw.isEmpty) {
      final seeded = _demoEntries();
      final encoded = seeded
          .map((e) => jsonEncode(e.toJson()))
          .toList();
      await prefs.setStringList(_key, encoded);
    }

    final entries = (prefs.getStringList(_key) ?? [])
        .map(
          (s) => LeaderboardEntry.fromJson(
            jsonDecode(s) as Map<String, dynamic>,
          ),
        )
        .toList();
    entries.sort(
      (a, b) =>
          b.questionReached.compareTo(a.questionReached),
    );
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
    entries.sort(
      (a, b) =>
          b.questionReached.compareTo(a.questionReached),
    );

    // Chỉ giữ top 10
    final trimmed = entries.take(_maxEntries).toList();
    final encoded = trimmed
        .map((e) => jsonEncode(e.toJson()))
        .toList();
    await prefs.setStringList(_key, encoded);
  }

  /// Xóa toàn bộ bảng xếp hạng.
  Future<void> clearLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
