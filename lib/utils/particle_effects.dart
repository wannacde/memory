import 'package:flutter/material.dart';
import 'dart:math';

class ParticleEffects {
  static Widget matchSuccess(Widget child) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ParticleWidget(
              particleCount: 15,
              colors: [Colors.amber, Colors.yellow, Colors.orange, Colors.green],
              duration: Duration(milliseconds: 1200),
            ),
          ),
        ),
      ],
    );
  }

  static Widget skillActivation(Widget child, Color color) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ParticleWidget(
              particleCount: 8,
              colors: [color, color.withOpacity(0.7)],
              duration: Duration(milliseconds: 600),
            ),
          ),
        ),
      ],
    );
  }

  static Widget victory(Widget child) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ParticleWidget(
              particleCount: 20,
              colors: [Colors.amber, Colors.yellow, Colors.red, Colors.blue],
              duration: Duration(milliseconds: 1500),
            ),
          ),
        ),
      ],
    );
  }
}

class ParticleWidget extends StatefulWidget {
  final int particleCount;
  final List<Color> colors;
  final Duration duration;

  ParticleWidget({
    required this.particleCount,
    required this.colors,
    required this.duration,
  });

  @override
  _ParticleWidgetState createState() => _ParticleWidgetState();
}

class _ParticleWidgetState extends State<ParticleWidget>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  List<Particle> particles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    // Generate particles
    for (int i = 0; i < widget.particleCount; i++) {
      particles.add(Particle(
        color: widget.colors[Random().nextInt(widget.colors.length)],
        size: Random().nextDouble() * 8 + 4,
        velocity: Offset(
          (Random().nextDouble() - 0.5) * 300,
          -Random().nextDouble() * 200 - 100,
        ),
        position: Offset(
          Random().nextDouble() * 100 + 20,
          Random().nextDouble() * 50 + 30,
        ),
      ));
    }

    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: ParticlePainter(particles, _controller.value),
          size: Size.infinite,
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class Particle {
  final Color color;
  final double size;
  final Offset velocity;
  final Offset position;

  Particle({
    required this.color,
    required this.size,
    required this.velocity,
    required this.position,
  });
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;

  ParticlePainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (Particle particle in particles) {
      double opacity = (1.0 - progress).clamp(0.0, 1.0);
      Paint paint = Paint()
        ..color = particle.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      Offset currentPosition = Offset(
        particle.position.dx + particle.velocity.dx * progress,
        particle.position.dy + particle.velocity.dy * progress + 50 * progress * progress,
      );

      canvas.drawCircle(currentPosition, particle.size * (1.0 - progress * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}