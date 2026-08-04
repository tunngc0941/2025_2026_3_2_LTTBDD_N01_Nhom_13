import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Một mục trong bảng xếp hạng.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.name,
    required this.prize,
    required this.questionReached,
    required this.date,
  });

  final String name;
  final String prize;
  final int questionReached;
  final DateTime date;

  Map<String, dynamic> toJson() => {
        'name': name,
        'prize': prize,
        'questionReached': questionReached,
        'date': date.toIso8601String(),
      };

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      name: json['name'] as String,
      prize: json['prize'] as String,
      questionReached: json['questionReached'] as int,
      date: DateTime.parse(json['date'] as String),
    );
  }
}

/// Dịch vụ lưu/đọc bảng xếp hạng.
class LeaderboardService {
  static const String _key = 'leaderboard';
  static const int _maxEntries = 10;

  List<LeaderboardEntry> _demoEntries() => const [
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

  Future<SharedPreferences> get _prefs async =>
      SharedPreferences.getInstance();

  List<LeaderboardEntry> _decode(List<String> raw) {
    return raw
        .map(
          (e) => LeaderboardEntry.fromJson(
            jsonDecode(e) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  List<String> _encode(List<LeaderboardEntry> entries) {
    return entries
        .map((e) => jsonEncode(e.toJson()))
        .toList();
  }

  void _sort(List<LeaderboardEntry> entries) {
    entries.sort(
      (a, b) => b.questionReached.compareTo(a.questionReached),
    );
  }

  Future<List<LeaderboardEntry>> getLeaderboard() async {
    final prefs = await _prefs;

    var raw = prefs.getStringList(_key);

    if (raw == null || raw.isEmpty) {
      raw = _encode(_demoEntries());
      await prefs.setStringList(_key, raw);
    }

    final entries = _decode(raw);
    _sort(entries);

    return entries;
  }

  Future<void> addEntry(LeaderboardEntry entry) async {
    final prefs = await _prefs;

    final entries = _decode(
      prefs.getStringList(_key) ?? const [],
    );

    entries.add(entry);
    _sort(entries);

    await prefs.setStringList(
      _key,
      _encode(entries.take(_maxEntries).toList()),
    );
  }

  Future<void> clearLeaderboard() async {
    final prefs = await _prefs;
    await prefs.remove(_key);
  }
}