import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static void login(int userId) {
    _prefs.setInt("user_id", userId);
  }

  static void logout() {
    _prefs.remove("user_id");
  }

  static int? getUserId() {
    return _prefs.getInt("user_id");
  }

  static bool isLoggedIn() {
    return _prefs.containsKey("user_id");
  }
}
