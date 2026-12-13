import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_buddy_kict/models/past_paper.dart';

class PaperStorage {
  static const _key = 'past_papers';

  Future<List<PastPaper>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded == null) return [];

    try {
      final decoded = jsonDecode(encoded) as List<dynamic>;
      return decoded
          .map(
            (item) =>
                PastPaper.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } catch (_) {
      await preferences.remove(_key);
      return [];
    }
  }

  Future<void> save(List<PastPaper> papers) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(papers.map((paper) => paper.toJson()).toList());
    await preferences.setString(_key, encoded);
  }
}
