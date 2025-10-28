import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../utils/hive_helper.dart';
import '../utils/zodiac_theme.dart';
import '../utils/micro_interactions.dart';
import '../utils/audio_manager.dart';
import '../providers/user_provider.dart';
import 'zodiac_duel_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  @override
  _AdminPanelScreenState createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  List<User> _users = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    AudioManager.startBackgroundMusic();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final userMaps = await HiveHelper.getAllUsers();
      setState(() {
        _users = userMaps.map((map) => User.fromMap(map)).toList();
      });
    } catch (e) {
      _showMessage('Lỗi tải danh sách: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _deleteUser(User user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa tài khoản "${user.username}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Xóa'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await HiveHelper.deleteUser(user.id);
      if (success) {
        _showMessage('Đã xóa tài khoản');
        _loadUsers();
      } else {
        _showMessage('Lỗi xóa tài khoản');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Panel'),
        backgroundColor: ZodiacTheme.primaryRed,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              Provider.of<UserProvider>(context, listen: false).logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: ZodiacTheme.primaryGradient),
        child: Column(
          children: [
            // Admin Info
            Container(
              margin: EdgeInsets.all(15),
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Icon(Icons.admin_panel_settings, size: 40, color: ZodiacTheme.primaryRed),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Consumer<UserProvider>(
                          builder: (context, userProvider, child) {
                            return Text(
                              'Chào mừng Admin: ${userProvider.currentUser?.username ?? "Admin"}',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            );
                          },
                        ),
                        Text('Quản lý hệ thống game'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Admin Functions
            Container(
              margin: EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  Expanded(
                    child: MicroInteractions.animatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ZodiacDuelScreen(vsAI: true, hardAI: false),
                          ),
                        );
                      },
                      color: Colors.green,
                      child: Container(
                        padding: EdgeInsets.all(15),
                        child: Column(
                          children: [
                            Icon(Icons.games, color: Colors.white),
                            Text('Test Game', style: TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: MicroInteractions.animatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SettingsScreen(),
                          ),
                        );
                      },
                      color: Colors.blue,
                      child: Container(
                        padding: EdgeInsets.all(15),
                        child: Column(
                          children: [
                            Icon(Icons.volume_up, color: Colors.white),
                            Text('Test Sound', style: TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // User Management
            Expanded(
              child: Container(
                margin: EdgeInsets.all(15),
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Quản Lý Người Chơi',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(Icons.refresh),
                          onPressed: _loadUsers,
                        ),
                      ],
                    ),
                    Divider(),
                    Expanded(
                      child: _isLoading
                          ? Center(child: CircularProgressIndicator())
                          : _users.isEmpty
                              ? Center(child: Text('Chưa có người chơi nào'))
                              : ListView.builder(
                                  itemCount: _users.length,
                                  itemBuilder: (context, index) {
                                    final user = _users[index];
                                    return Card(
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          child: Text(user.username[0].toUpperCase()),
                                        ),
                                        title: Text(user.username),
                                        subtitle: Text('Tạo: ${user.createdAt}'),
                                        trailing: IconButton(
                                          icon: Icon(Icons.delete, color: Colors.red),
                                          onPressed: () => _deleteUser(user),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}