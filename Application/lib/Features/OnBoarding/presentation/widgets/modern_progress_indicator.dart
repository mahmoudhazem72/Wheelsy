import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/core/utiles/methods/build_progress_indicator.dart';

class ModernProgressIndicator extends StatelessWidget {
  final int currentIndex;

  const ModernProgressIndicator({
    super.key,
    this.currentIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        buildProgressIndicator(currentIndex == 0),
        const SizedBox(width: 12),
        buildProgressIndicator(currentIndex == 1),
        const SizedBox(width: 12),
        buildProgressIndicator(currentIndex == 2),
      ],
    );
  }
}