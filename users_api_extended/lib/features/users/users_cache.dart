import 'users_cache_io.dart'
    if (dart.library.js_interop) 'users_cache_web.dart'
    as platform;

import 'user.dart';

class UsersCache {
  final platform.UsersCache _implementation = platform.UsersCache();

  Future<void> save(List<User> users) => _implementation.save(users);

  Future<List<User>?> load() => _implementation.load();
}
