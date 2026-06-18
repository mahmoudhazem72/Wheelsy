import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/core/themes/app_colors.dart';
import 'package:wheelsy_version1_app/features/Splash/presentation/widgets/animated_background_glow.dart';
import 'package:wheelsy_version1_app/features/Splash/presentation/widgets/animated_logo.dart';



class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Pulse animation for logo
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Fade in for text
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _fadeController.forward();

    // Navigate after splash
    _navigateToOnboarding();
  }

  void _navigateToOnboarding() async {
    await Future.delayed(const Duration(seconds: 4)); // Reduced slightly for better UX while checking Auth

    if (mounted) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
          if (doc.exists) {
            final role = doc.data()?['role'];
            if (role == 'patient') {
              context.go(AppRoutes.patientHome);
              return;
            } else if (role == 'caregiver') {
              context.go(AppRoutes.caregiverHome);
              return;
            }
          }
        } catch (e) {
          // If error fetching role, fall through to onboarding
        }
      }
      context.go(AppRoutes.onboarding);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.kPrimaryColor1, AppColors.kPrimaryColor2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Animated background glow (darker tint)
            AnimatedBackgroundGlow(pulseController: _pulseController, size: size),

            // Main content
            AnimatedLogo(fadeAnimation: _fadeAnimation, pulseAnimation: _pulseAnimation),
          ],
        ),
      ),
    );
  }
}

