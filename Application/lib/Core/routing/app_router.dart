import 'package:go_router/go_router.dart';
import 'package:wheelsy_version1_app/Core/routing/app_routes.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/views/all_caregivers_view.dart';
import 'package:wheelsy_version1_app/Features/Auth/CaregiverLogin/presentation/views/caregiver_login_view.dart';
import 'package:wheelsy_version1_app/Features/Auth/CaregiverRegister/presentation/views/caregiver_register_view.dart';
import 'package:wheelsy_version1_app/Features/Auth/PatientRegister/presentation/views/patient_register_view.dart';
import 'package:wheelsy_version1_app/Features/Auth/PatientScanQR/presentation/views/patient_scan_qr_view.dart';
import 'package:wheelsy_version1_app/Features/Auth/PatinetLogin/presentation/views/patient_login_view.dart';
import 'package:wheelsy_version1_app/Features/Auth/VerifyEmail/presentation/views/verify_email_view.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/cubit/caregiver_cubit/caregiver_dashboard_cubit.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/views/all_patients_page.dart';
import 'package:wheelsy_version1_app/Features/CaregiverSide/presentation/views/caregiver_view.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/cubit/patient_home_cubit.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/views/patient_home.dart';
import 'package:wheelsy_version1_app/Features/PatientSide/presentation/views/patient_notifications_view.dart';
import 'package:wheelsy_version1_app/Features/SelectSide/presentation/views/selectSide_view.dart';
import 'package:wheelsy_version1_app/Features/OnBoarding/presentation/views/onboarding_view1.dart';
import 'package:wheelsy_version1_app/Features/Splash/presentation/views/splash_view.dart';

import '../../Features/Auth/OtpEntry/presentation/views/otp_entry_view.dart';

class AppRouter {
  static final GoRouter appRouter = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashView(),
      ),

      // Add other routes here
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingView1(),
      ),

      GoRoute(
        path: AppRoutes.selectSide,
        builder: (context, state) => SelectSideView(),
      ),

      GoRoute(
        path: AppRoutes.patientScanQR,
        builder: (context, state) => const PatientScanQrView(),
      ),

      GoRoute(
        path: AppRoutes.patientLogin,
        builder: (context, state) => PatientLoginView(),
      ),

      GoRoute(
        path: AppRoutes.caregiverLogin,
        builder: (context, state) => CaregiverLoginView(),
      ),

      GoRoute(
        path: AppRoutes.patientRegistration,
        builder: (context, state) {
          final otp = state.extra as String?;
          return PatientRegisterView(otp: otp);
        },
      ),
      GoRoute(
        path: AppRoutes.caregiverRegistration,
        builder: (context, state) => const CaregiverRegisterView(),
      ),

      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => const VerifyEmailView(),
      ),

      GoRoute(
        path: AppRoutes.otpEntry,
        builder: (context, state) => const OtpEntryView(),
      ),

      GoRoute(
        path: AppRoutes.patientHome,
        builder: (context, state) => const PatientHome(),
      ),

      GoRoute(
        path: AppRoutes.patientNotifications,
        builder: (context, state) => const PatientNotificationsView(),
      ),

      GoRoute(
        path: AppRoutes.allCaregivers,
        builder: (context, state) {
          final cubit = state.extra as PatientHomeCubit?;
          return AllCaregiversView(homeCubit: cubit);
        },
      ),

      GoRoute(
        path: AppRoutes.allPatients,
        builder: (context, state) {
          final cubit = state.extra as CaregiverDashboardCubit?;
          return AllPatientsPage(dashboardCubit: cubit);
        },
      ),

      GoRoute(
        path: AppRoutes.caregiverHome,
        builder: (context, state) => const CaregiverView(),
      ),
    ],
  );
}
