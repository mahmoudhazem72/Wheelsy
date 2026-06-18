import 'package:flutter/material.dart';

import '../../../../Core/themes/app_colors.dart';
import 'pulse_ring.dart';



class PulsingBellIcon extends StatelessWidget {
  const PulsingBellIcon({
    super.key,
    required this.pulse1,
    required this.pulse2,
    required this.scaleAnim,
    required this.fadeAnim,
  });

  final Animation<double> pulse1;
  final Animation<double> pulse2;
  final Animation<double> scaleAnim;
  final Animation<double> fadeAnim;

  static const double _baseSize = 90.0;
  static const double _maxExtra = 60.0;

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: scaleAnim,
      child: FadeTransition(
        opacity: fadeAnim,
        child: SizedBox(
          width: _baseSize + _maxExtra * 2,
          height: _baseSize + _maxExtra * 2,
          child: AnimatedBuilder(
            animation: Listenable.merge([pulse1, pulse2]),
            builder: (context, _) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  PulseRing(
                    fraction: pulse1.value,
                    maxRadius: _baseSize / 2 + _maxExtra,
                    color: AppColors.kEmergencyRingOuter,
                  ),
                  PulseRing(
                    fraction: pulse2.value,
                    maxRadius: _baseSize / 2 + _maxExtra * 0.55,
                    color: AppColors.kEmergencyRingMiddle,
                  ),
                  // Core circle
                  Container(
                    width: _baseSize,
                    height: _baseSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [
                          AppColors.kEmergencyIconCore,
                          AppColors.kEmergencyBanner,
                        ],
                        center: Alignment(-0.3, -0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.kEmergencyRed.withOpacity(0.4),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}