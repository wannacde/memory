import 'hive_helper.dart';

class StorageHelper {
  static int? _currentUserId;

  static void setCurrentUser(int userId) {
    _currentUserId = userId;
  }

  static Future<void> updateUserSettings(Map<String, dynamic> settings) async {
    if (_currentUserId != null) {
      await HiveHelper.updateUserSettings(_currentUserId!, settings);
    }
  }

  static Future<Map<String, dynamic>?> getUserSettings() async {
    if (_currentUserId != null) {
      return await HiveHelper.getUserSettings(_currentUserId!);
    }
    return null;
  }

  static Future<void> clearAll() async {
    await HiveHelper.clearDatabase();
  }
}