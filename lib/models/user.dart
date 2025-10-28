class User {
  final int id;
  final String username;
  final String password;
  final String role;
  bool soundEnabled;
  bool musicEnabled;
  bool hapticEnabled;
  double masterVolume;
  double effectsVolume;
  double musicVolume;
  final String createdAt;

  User({
    required this.id,
    required this.username,
    required this.password,
    required this.role,
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.hapticEnabled = true,
    this.masterVolume = 1.0,
    this.effectsVolume = 1.0,
    this.musicVolume = 1.0,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isPlayer => role == 'player';

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      role: map['role'],
      soundEnabled: map['sound_enabled'] == 1,
      musicEnabled: map['music_enabled'] == 1,
      hapticEnabled: map['haptic_enabled'] == 1,
      masterVolume: map['master_volume'] ?? 1.0,
      effectsVolume: map['effects_volume'] ?? 1.0,
      musicVolume: map['music_volume'] ?? 1.0,
      createdAt: map['created_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'role': role,
      'sound_enabled': soundEnabled ? 1 : 0,
      'music_enabled': musicEnabled ? 1 : 0,
      'haptic_enabled': hapticEnabled ? 1 : 0,
      'master_volume': masterVolume,
      'effects_volume': effectsVolume,
      'music_volume': musicVolume,
      'created_at': createdAt,
    };
  }
}