import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';

class HiveHelper {
  static const String _usersBox = 'users';
  static const String _settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters if needed
    // Hive.registerAdapter(UserAdapter());
    
    await Hive.openBox(_usersBox);
    await Hive.openBox(_settingsBox);
    
    // Create default admin if not exists
    await _createDefaultAdmin();
  }

  static Future<void> _createDefaultAdmin() async {
    final usersBox = Hive.box(_usersBox);
    
    // Check if admin exists
    bool adminExists = false;
    for (var key in usersBox.keys) {
      final userData = usersBox.get(key);
      if (userData['username'] == 'admin') {
        adminExists = true;
        break;
      }
    }
    
    if (!adminExists) {
      await usersBox.add({
        'username': 'admin',
        'password': 'admin123',
        'role': 'admin',
        'sound_enabled': true,
        'music_enabled': true,
        'haptic_enabled': true,
        'master_volume': 1.0,
        'effects_volume': 1.0,
        'music_volume': 1.0,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  // User operations
  static Future<Map<String, dynamic>?> loginUser(String username, String password) async {
    try {
      final usersBox = Hive.box(_usersBox);
      print('🔑 Login attempt: $username');
      print('📊 Total users in box: ${usersBox.length}');
      
      for (var key in usersBox.keys) {
        final userData = usersBox.get(key);
        print('🔍 Checking user: ${userData['username']}');
        if (userData['username'] == username && userData['password'] == password) {
          print('✅ Login successful: $username');
          return Map<String, dynamic>.from(userData)..['id'] = key;
        }
      }
      
      print('❌ Login failed: $username');
      return null;
    } catch (e) {
      print('❌ Login error: $e');
      return null;
    }
  }

  static Future<bool> registerUser(String username, String password) async {
    try {
      final usersBox = Hive.box(_usersBox);
      print('📊 Registering user: $username');
      
      // Check if username exists
      for (var key in usersBox.keys) {
        final userData = usersBox.get(key);
        if (userData['username'] == username) {
          print('❌ Username already exists: $username');
          return false;
        }
      }
      
      // Create new user
      final newUserData = {
        'username': username,
        'password': password,
        'role': 'player',
        'sound_enabled': true,
        'music_enabled': true,
        'haptic_enabled': true,
        'master_volume': 1.0,
        'effects_volume': 1.0,
        'music_volume': 1.0,
        'created_at': DateTime.now().toIso8601String(),
      };
      
      final key = await usersBox.add(newUserData);
      print('✅ User registered successfully: $username with key: $key');
      
      // Verify the user was saved
      final savedUser = usersBox.get(key);
      print('🔍 Verification - Saved user: ${savedUser['username']}');
      
      return true;
    } catch (e) {
      print('❌ Registration error: $e');
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    final usersBox = Hive.box(_usersBox);
    List<Map<String, dynamic>> users = [];
    
    for (var key in usersBox.keys) {
      final userData = usersBox.get(key);
      if (userData['role'] == 'player') {
        users.add(Map<String, dynamic>.from(userData)..['id'] = key);
      }
    }
    
    return users;
  }

  static Future<bool> deleteUser(dynamic userId) async {
    final usersBox = Hive.box(_usersBox);
    
    if (usersBox.containsKey(userId)) {
      final userData = usersBox.get(userId);
      if (userData['role'] == 'player') {
        await usersBox.delete(userId);
        return true;
      }
    }
    return false;
  }

  static Future<void> updateUserSettings(dynamic userId, Map<String, dynamic> settings) async {
    final usersBox = Hive.box(_usersBox);
    
    if (usersBox.containsKey(userId)) {
      final userData = Map<String, dynamic>.from(usersBox.get(userId));
      userData.addAll(settings);
      await usersBox.put(userId, userData);
    }
  }

  static Future<Map<String, dynamic>?> getUserSettings(dynamic userId) async {
    final usersBox = Hive.box(_usersBox);
    
    if (usersBox.containsKey(userId)) {
      return Map<String, dynamic>.from(usersBox.get(userId));
    }
    return null;
  }

  static Future<bool> updateUser(dynamic userId, String username, String password) async {
    final usersBox = Hive.box(_usersBox);
    
    if (usersBox.containsKey(userId)) {
      final userData = Map<String, dynamic>.from(usersBox.get(userId));
      if (userData['role'] == 'player') {
        userData['username'] = username;
        userData['password'] = password;
        await usersBox.put(userId, userData);
        return true;
      }
    }
    return false;
  }

  static Future<void> clearDatabase() async {
    final usersBox = Hive.box(_usersBox);
    
    // Remove all players, keep admin
    List<dynamic> keysToDelete = [];
    for (var key in usersBox.keys) {
      final userData = usersBox.get(key);
      if (userData['role'] == 'player') {
        keysToDelete.add(key);
      }
    }
    
    for (var key in keysToDelete) {
      await usersBox.delete(key);
    }
  }

  static Future<void> clearAllUsers() async {
    await clearDatabase();
  }
}