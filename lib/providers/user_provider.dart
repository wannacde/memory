import 'package:flutter/foundation.dart';
import '../models/user.dart';

class UserProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setUser(User user) {
    _currentUser = user;
    _isLoading = false;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void updateUserSettings({
    bool? soundEnabled,
    bool? musicEnabled,
    bool? hapticEnabled,
    double? masterVolume,
    double? effectsVolume,
    double? musicVolume,
  }) {
    if (_currentUser != null) {
      _currentUser!.soundEnabled = soundEnabled ?? _currentUser!.soundEnabled;
      _currentUser!.musicEnabled = musicEnabled ?? _currentUser!.musicEnabled;
      _currentUser!.hapticEnabled = hapticEnabled ?? _currentUser!.hapticEnabled;
      _currentUser!.masterVolume = masterVolume ?? _currentUser!.masterVolume;
      _currentUser!.effectsVolume = effectsVolume ?? _currentUser!.effectsVolume;
      _currentUser!.musicVolume = musicVolume ?? _currentUser!.musicVolume;
      notifyListeners();
    }
  }
}