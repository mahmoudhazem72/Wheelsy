import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../Features/Auth/data/data_sources/auth_data_source.dart';
import '../../Features/Auth/data/repositories_impl/auth_repo_impl.dart';
import '../../Features/Auth/domain/repositories/auth_repo.dart';
import '../../Features/Auth/presentation/manager/auth_bloc/auth_bloc.dart';
import '../../Features/voice_recognition/data/voice_recognition_service.dart';
import '../../Features/vision_detection/data/vision_detection_service.dart';
import 'ai_coordinator_service.dart';

final sl = GetIt.instance;

void setupServiceLocator() {
  // ── Firebase ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // ── Data Sources ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthDataSource>(
    () => AuthDataSource(
      firebaseAuth: sl<FirebaseAuth>(),
      firestore: sl<FirebaseFirestore>(),
    ),
  );

  // ── Repositories ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(authDataSource: sl<AuthDataSource>()),
  );

  // ── Auth Bloc ─────────────────────────────────────────────────────────────
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(authRepo: sl<AuthRepo>()),
  );

  // ── AI Services (lazy singletons — initialized only when first accessed) ──
  //
  // Each service is a true singleton: one instance for the entire app lifetime.
  // They survive orientation changes, notification shades, and BLE events.

  sl.registerLazySingleton<VoiceRecognitionService>(
    () => VoiceRecognitionServiceImpl(),
  );

  sl.registerLazySingleton<VisionDetectionService>(
    () => VisionDetectionServiceImpl(),
  );

  // AiCoordinatorService self-manages its singleton via factory constructor.
  // Registering it here gives cubit/widget access through sl<AiCoordinatorService>().
  sl.registerLazySingleton<AiCoordinatorService>(
    () => AiCoordinatorService(),
  );
}
