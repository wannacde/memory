import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'audio_manager.dart';

class MicroInteractions {
  // Animated Button with sound and haptic
  static Widget animatedButton({
    required Widget child,
    required VoidCallback onPressed,
    Color? color,
    double scale = 0.95,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isPressed = false;

        return GestureDetector(
          onTapDown: (_) {
            setState(() => isPressed = true);
            HapticFeedback.lightImpact();
            AudioManager.playButtonPress();
          },
          onTapUp: (_) {
            setState(() => isPressed = false);
            onPressed();
          },
          onTapCancel: () => setState(() => isPressed = false),
          child: AnimatedScale(
            scale: isPressed ? scale : 1.0,
            duration: Duration(milliseconds: 100),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 100),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                boxShadow: isPressed
                    ? []
                    : [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }


}
