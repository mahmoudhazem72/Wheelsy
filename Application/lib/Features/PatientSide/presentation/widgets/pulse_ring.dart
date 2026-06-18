import 'package:flutter/material.dart';

class PulseRing extends StatelessWidget {
  const PulseRing({
    super.key,
    required this.fraction,
    required this.maxRadius,
    required this.color,
  });

  final double fraction;
  final double maxRadius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: (1 - fraction).clamp(0.0, 1.0),
      child: Container(
        width: maxRadius * 2 * fraction,
        height: maxRadius * 2 * fraction,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}