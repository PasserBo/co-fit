import 'package:shared_preferences/shared_preferences.dart';

import '../domain/recent_decks_repository.dart';

/// 每个用户一个键,值是牌组引用的列表。
class SharedPreferencesRecentDecksRepository implements RecentDecksRepository {
  static String _key(String userId) => 'cofit.recent_decks.v1.$userId';

  @override
  Future<List<String>> load({required String userId}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key(userId)) ?? const <String>[];
  }

  @override
  Future<void> save({
    required String userId,
    required List<String> refs,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key(userId), refs);
  }
}

/// 测试 / 未登录用。
class InMemoryRecentDecksRepository implements RecentDecksRepository {
  final Map<String, List<String>> _refs = {};

  @override
  Future<List<String>> load({required String userId}) async =>
      List.unmodifiable(_refs[userId] ?? const <String>[]);

  @override
  Future<void> save({
    required String userId,
    required List<String> refs,
  }) async {
    _refs[userId] = List.of(refs);
  }
}
