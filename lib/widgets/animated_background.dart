import 'package:flutter/material.dart';
import 'dart:math' as math;

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final List<Color> colors;

  const AnimatedBackground({
    super.key,
    required this.child,
    this.colors = const [
      Color(0xFF6C63FF),
      Color(0xFFFF6584),
      Color(0xFF00D9FF),
    ],
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Fond avec gradient animé
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: widget.colors,
                  begin: Alignment(
                    math.cos(_controller.value * 2 * math.pi),
                    math.sin(_controller.value * 2 * math.pi),
                  ),
                  end: Alignment(
                    -math.cos(_controller.value * 2 * math.pi),
                    -math.sin(_controller.value * 2 * math.pi),
                  ),
                ),
              ),
            );
          },
        ),
        // Particules décoratives
        ...List.generate(20, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final offset = (_controller.value + index / 20) % 1.0;
              return Positioned(
                left: (index % 5) * MediaQuery.of(context).size.width / 5,
                top: offset * MediaQuery.of(context).size.height,
                child: Opacity(
                  opacity: 0.1,
                  child: Container(
                    width: 50 + (index % 3) * 20,
                    height: 50 + (index % 3) * 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
              );
            },
          );
        }),
        // Contenu
        widget.child,
      ],
    );
  }
}
