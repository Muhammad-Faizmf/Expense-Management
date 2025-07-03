import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static String userId = 'USERID';
  static String login = 'LOGIN';
  static String token = 'TOKEN';

  static Box? _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox('Todo_session');
  }

  static void setLogin(bool value) {
    _box!.put(login, value);
  }

  static bool? getLogin() {
    return _box?.get(login) ?? false;
  }

  static void setUserId(int value) {
    _box!.put(userId, value);
  }

  static int? getUserId() {
    return _box!.get(userId);
  }

  static void setToken(String value) {
    _box!.put(token, value);
  }

  static String? getToken() {
    return _box!.get(token);
  }

  static void deleteHiveData() async {
    _box!.put(login, false);
    _box!.put(userId, "");
    _box!.put(token, "");
  }
}
