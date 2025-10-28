import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/audio_manager.dart';
import '../utils/micro_interactions.dart';
import '../utils/zodiac_theme.dart';
import '../providers/user_provider.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cài Đặt'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            AudioManager.playButtonPress();
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple[100]!, Colors.pink[100]!],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            _buildSectionHeader('🔊 Âm Thanh'),
            _buildSoundToggle(),
            SizedBox(height: 20),
            _buildVolumeSlider(
              'Âm Lượng Tổng',
              Icons.volume_up,
              AudioManager.masterVolume,
              AudioManager.setMasterVolume,
            ),
            _buildVolumeSlider(
              'Hiệu Ứng Âm Thanh',
              Icons.music_note,
              AudioManager.effectsVolume,
              AudioManager.setEffectsVolume,
            ),
            _buildVolumeSlider(
              'Nhạc Nền',
              Icons.library_music,
              AudioManager.musicVolume,
              AudioManager.setMusicVolume,
            ),
            _buildVolumeSlider(
              'Âm Thanh Môi Trường',
              Icons.nature,
              AudioManager.ambientVolume,
              AudioManager.setAmbientVolume,
            ),
            SizedBox(height: 30),
            _buildSectionHeader('🎮 Game'),
            _buildTestButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: ZodiacTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildSoundToggle() {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                AudioManager.isSoundEnabled ? Icons.volume_up : Icons.volume_off,
                color: ZodiacTheme.primaryRed,
                size: 24,
              ),
              SizedBox(width: 15),
              Text(
                'Bật Âm Thanh',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          Switch(
            value: AudioManager.isSoundEnabled,
            onChanged: (value) {
              setState(() {
                AudioManager.toggleSound();
              });
            },
            activeColor: Colors.deepPurple,
          ),
        ],
      ),
    );
  }

  Widget _buildVolumeSlider(
    String title,
    IconData icon,
    double value,
    Function(double) onChanged,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: ZodiacTheme.primaryRed, size: 20),
              SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Spacer(),
              Text(
                '${(value * 100).round()}%',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.deepPurple,
              inactiveTrackColor: Colors.grey[300],
              thumbColor: Colors.deepPurple,
              overlayColor: Colors.deepPurple.withOpacity(0.2),
              trackHeight: 4,
            ),
            child: Slider(
              value: value,
              min: 0.0,
              max: 1.0,
              divisions: 20,
              onChanged: AudioManager.isSoundEnabled ? (newValue) {
                setState(() {
                  onChanged(newValue);
                });
              } : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestButtons() {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Test Âm Thanh',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 15),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildTestButton('Lật Thẻ', Icons.flip_to_front, () => AudioManager.playCardFlip()),
              _buildTestButton('Ghép Đúng', Icons.check_circle, () => AudioManager.playMatch()),
              _buildTestButton('Ghép Sai', Icons.cancel, () => AudioManager.playMatchFail()),
              _buildTestButton('Kỹ Năng', Icons.flash_on, () => AudioManager.playSkill('skill')),
              _buildTestButton('Thắng', Icons.celebration, () => AudioManager.playVictory()),
              _buildTestButton('Thua', Icons.sentiment_dissatisfied, () => AudioManager.playLose()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTestButton(String label, IconData icon, VoidCallback onPressed) {
    return MicroInteractions.animatedButton(
      onPressed: onPressed,
      color: Colors.deepPurple[50],
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.deepPurple.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: ZodiacTheme.primaryRed),
            SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: ZodiacTheme.primaryRed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}