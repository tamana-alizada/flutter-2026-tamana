import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

class UsersResult {
  const UsersResult({required this.items, required this.fromCache});

  final List<User> items;
  final bool fromCache;
}

class UserRepository {
  UserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  Future<UsersResult> getAll() async {
    try {
      final data = await _api.getJson('/users');
      if (data is! List) {
        throw const BadResponseException('Expected a JSON list at /users');
      }
      final fresh = data
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
      try {
        await _cache.save(fresh);
      } catch (_) {}
      return UsersResult(items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return UsersResult(items: saved, fromCache: true);
    }
  }

  Future<User> getById(int id) async {
    final data = await _api.getJson('/users/$id');
    if (data is! Map<String, dynamic>) {
      throw const BadResponseException('Expected a JSON object for user');
    }
    try {
      return User.fromJson(data);
    } on Object catch (error) {
      throw BadResponseException('users/$id: $error');
    }
  }

  Future<User> create(User draft) async {
    final data = await _api.postJson('/users', draft.toJson());
    if (data is! Map<String, dynamic>) {
      throw const BadResponseException('Expected a JSON object after POST');
    }
    try {
      return User.fromJson(data);
    } on Object catch (error) {
      throw BadResponseException('POST users: $error');
    }
  }

  Future<void> saveCurrentList(List<User> users) async {
    try {
      await _cache.save(users);
    } catch (_) {}
  }

  void close() => _api.close();
}
