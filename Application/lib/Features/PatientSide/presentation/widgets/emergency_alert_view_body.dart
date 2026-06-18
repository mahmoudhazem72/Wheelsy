import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../Core/themes/app_colors.dart';
import '../../cubit/emergency_alert_cubit.dart';
import 'alert_subtitle.dart';
import 'alert_title.dart';
import 'cancel_alert_button.dart';
import 'emergency_banner.dart';
import 'pulsing_bell_icon.dart';

class EmergencyAlertViewBody extends StatefulWidget {
  const EmergencyAlertViewBody({super.key});

  @override
  State<EmergencyAlertViewBody> createState() => _EmergencyAlertScreenState();
}

class _EmergencyAlertScreenState extends State<EmergencyAlertViewBody>
    with TickerProviderStateMixin {
  // ── Pulse rings ────────────────────────────
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse1;
  late final Animation<double> _pulse2;

  // ── Icon entrance ──────────────────────────
  late final AnimationController _entranceCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  // ── Banner slide ───────────────────────────
  late final AnimationController _bannerCtrl;
  late final Animation<Offset> _bannerSlide;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _pulse1 = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut);
    _pulse2 = CurvedAnimation(
      parent: _pulseCtrl,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    );

    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scaleAnim =
        CurvedAnimation(parent: _entranceCtrl, curve: Curves.elasticOut);
    _fadeAnim = CurvedAnimation(
      parent: _entranceCtrl,
      curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
    );

    _bannerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _bannerSlide = Tween<Offset>(
      begin: const Offset(0, -1.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _bannerCtrl, curve: Curves.easeOutCubic),
    );

    Future.delayed(
      const Duration(milliseconds: 100),
          () => _bannerCtrl.forward(),
    );
    Future.delayed(
      const Duration(milliseconds: 350),
          () => _entranceCtrl.forward(),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _entranceCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return BlocConsumer<EmergencyAlertCubit, EmergencyAlertState>(
      listener: (context, state) {
        if (state.status == EmergencyAlertStatus.cancelled) {
          // TODO: navigate away or show a confirmation dialog
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Alert cancelled')),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.kEmergencyBackground,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Banner ─────────────────
                SlideTransition(
                  position: _bannerSlide,
                  child: const EmergencyBanner(),
                ),

                // ── Scrollable body ────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: mq.size.height -
                            mq.padding.top -
                            mq.padding.bottom -
                            80,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 40),

                            // Pulsing icon
                            PulsingBellIcon(
                              pulse1: _pulse1,
                              pulse2: _pulse2,
                              scaleAnim: _scaleAnim,
                              fadeAnim: _fadeAnim,
                            ),

                            const SizedBox(height: 36),

                            FadeTransition(
                              opacity: _fadeAnim,
                              child: const AlertTitle(),
                            ),

                            const SizedBox(height: 12),

                            FadeTransition(
                              opacity: _fadeAnim,
                              child: const AlertSubtitle(),
                            ),

                            const SizedBox(height: 48),

                            FadeTransition(
                              opacity: _fadeAnim,
                              child: CancelAlertButton(
                                onPressed: () => context
                                    .read<EmergencyAlertCubit>()
                                    .cancelAlert(),
                              ),
                            ),

                            SizedBox(
                              height: math.max(mq.padding.bottom, 24),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}