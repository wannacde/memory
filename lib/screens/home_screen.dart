import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/audio_manager.dart';
import '../utils/screen_transitions.dart';
import '../utils/micro_interactions.dart';
import '../utils/zodiac_theme.dart';
import '../providers/user_provider.dart';

import 'how_to_play_screen.dart';
import 'zodiac_duel_screen.dart';
import 'zodiac_collection_screen.dart';
import 'team_battle_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);

    // Bắt đầu background music
    AudioManager.startBackgroundMusic();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: ZodiacTheme.primaryGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Column(
                children: [
                  // Dải icon 12 con giáp
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: SizedBox(
                      height: 60,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (int i = 0; i < [
                            '🐀',
                            '🐂',
                            '🐅',
                            '🐇',
                            '🐉',
                            '🐍',
                            '🐎',
                            '🐐',
                            '🐒',
                            '🐓',
                            '🐕',
                            '🐖',
                          ].length; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.0,
                              ),
                              child: CircleAvatar(
                                radius: 25,
                                backgroundColor: ZodiacTheme.primaryGold
                                    .withOpacity(0.8),
                                child: Text(
                                  [
                                    '🐀',
                                    '🐂',
                                    '🐅',
                                    '🐇',
                                    '🐉',
                                    '🐍',
                                    '🐎',
                                    '🐐',
                                    '🐒',
                                    '🐓',
                                    '🐕',
                                    '🐖',
                                  ][i],
                                  style: TextStyle(fontSize: 28),
                                ),
                              ).animate().fadeIn(delay: Duration(milliseconds: i * 100)).scale(),
                            ),
                        ],
                      ),
                    ),
                  ),
                  // Header
                  Container(
                    padding: EdgeInsets.all(20),
                    margin: EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.2),
                          Colors.white.withOpacity(0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Memory Zodiac Duel',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: ZodiacTheme.primaryGold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black45,
                                      offset: Offset(2, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 5.0),
                                child: SizedBox(height: 5),
                              ),
                              Text(
                                'Chiến đấu với 12 Con Giáp',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: ZodiacTheme.lightGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: MicroInteractions.animatedButton(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              AudioManager.playButtonPress();
                              setState(() {
                                AudioManager.toggleSound();
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              child: Icon(
                                AudioManager.isSoundEnabled
                                    ? Icons.volume_up
                                    : Icons.volume_off,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().slideY(begin: -0.3).fadeIn(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: SizedBox(height: 24),
                  ),

                  // Zodiac Duel Modes
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    margin: EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ZodiacTheme.primaryRed.withOpacity(0.8),
                          ZodiacTheme.primaryRed.withOpacity(0.6),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: ZodiacTheme.primaryRed.withOpacity(0.3),
                          blurRadius: 15,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Text(
                      'Chọn Chế Độ Chiến Đấu:',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  _buildDuelModeCard(
                    'Đấu Người Chơi',
                    'Chiến đấu với người chơi khác',
                    '👥',
                    Colors.green,
                    'pvp',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: SizedBox(height: 15),
                  ),
                  _buildDuelModeCard(
                    'Đấu AI',
                    'Chiến đấu với máy tính',
                    '🤖',
                    Colors.blue,
                    'ai',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: SizedBox(height: 20),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    margin: EdgeInsets.only(bottom: 15, top: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.purple.withOpacity(0.7),
                          Colors.purple.withOpacity(0.5),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purple.withOpacity(0.3),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Text(
                      'Chế Độ Đặc Biệt:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  _buildDuelModeCard(
                    'Chiến Đội',
                    'Chế độ hợp tác 2v2',
                    '👥👥',
                    Colors.purple,
                    'team',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: SizedBox(height: 24),
                  ),

                  // How to Play Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: 1.0 + (_pulseController.value * 0.05),
                            child: MicroInteractions.animatedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                AudioManager.playButtonPress();
                                Navigator.push(
                                  context,
                                  ScreenTransitions.fadeTransition(
                                    HowToPlayScreen(),
                                  ),
                                );
                              },
                              color: Colors.white,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 25,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: Text(
                                  'Hướng Dẫn',
                                  style: TextStyle(color: Colors.purple),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      MicroInteractions.animatedButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          AudioManager.playButtonPress();
                          Navigator.push(
                            context,
                            ScreenTransitions.fadeTransition(
                              ZodiacCollectionScreen(),
                            ),
                          );
                        },
                        color: Colors.white,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Text(
                            'Sách Các Con Giáp',
                            style: TextStyle(color: Colors.deepPurple),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: SizedBox(height: 20),
                  ),

                  // Settings Button
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 40),
                    child: MicroInteractions.animatedButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        AudioManager.playButtonPress();
                        Navigator.push(
                          context,
                          ScreenTransitions.slideFromBottom(SettingsScreen()),
                        );
                      },
                      color: Colors.white.withOpacity(0.2),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 15,
                        ),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.3),
                              Colors.white.withOpacity(0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.5),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 15,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.settings, color: Colors.white, size: 24),
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: SizedBox(width: 12),
                            ),
                            Text(
                              'Cài Đặt',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDuelModeCard(
    String title,
    String subtitle,
    String emoji,
    Color color,
    String mode,
  ) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: MicroInteractions.animatedButton(
          onPressed: () {
            HapticFeedback.mediumImpact();
            AudioManager.playButtonPress();
            if (mode == 'team') {
              Navigator.push(
                context,
                ScreenTransitions.slideFromRight(TeamBattleScreen()),
              );
            } else if (mode == 'ai') {
              Navigator.push(
                context,
                ScreenTransitions.slideFromRight(
                  ZodiacDuelScreen(vsAI: true, hardAI: false),
                ),
              );
            } else {
              Navigator.push(
                context,
                ScreenTransitions.slideFromRight(
                  ZodiacDuelScreen(vsAI: false, hardAI: false),
                ),
              );
            }
          },
          color: Colors.white,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white, Colors.grey[50]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
                BoxShadow(
                  color: color.withOpacity(0.15),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
              border: Border.all(color: color.withOpacity(0.18), width: 1.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.3),
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(emoji, style: TextStyle(fontSize: 28)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: SizedBox(width: 20),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: SizedBox(height: 4),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.arrow_forward_ios, color: color, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }



  @override
  void dispose() {
    _pulseController.dispose();
    // Không dừng nhạc nền ở đây vì sẽ chuyển sang game screen
    super.dispose();
  }
}
