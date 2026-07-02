import 'dart:math';
import 'package:flutter/material.dart';

/// Animates between a [front] and [back] widget with a smooth 3-D flip.
/// Driven externally by the [showBack] boolean.
class FlipCard extends StatelessWidget {
  final Widget front;
  final Widget back;
  final bool showBack;
  final Duration duration;

  const FlipCard({
    super.key,
    required this.front,
    required this.back,
    required this.showBack,
    this.duration = const Duration(milliseconds: 350),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: showBack ? 1 : 0),
      duration: duration,
      curve: Curves.easeInOut,
      builder: (context, value, _) {
        final angle = value * pi;
        final isBack = angle > pi / 2;

        final child = isBack
            ? Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..rotateY(pi),
                child: back,
              )
            : front;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          child: child,
        );
      },
    );
  }
}
