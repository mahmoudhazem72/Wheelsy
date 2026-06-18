import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:wheelsy_version1_app/Features/Auth/data/data_sources/auth_data_source.dart';
import 'package:wheelsy_version1_app/Features/Auth/data/repositories_impl/auth_repo_impl.dart';
import 'package:wheelsy_version1_app/Features/Auth/domain/repositories/auth_repo.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_bloc.dart';

final sl = GetIt.instance;

void setupServiceLocator() {
  // Firebase Singletons
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // Data Sources
  sl.registerLazySingleton<AuthDataSource>(
    () => AuthDataSource(
      firebaseAuth: sl<FirebaseAuth>(),
      firestore: sl<FirebaseFirestore>(),
    ),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(authDataSource: sl<AuthDataSource>()),
  );

  // BLoCs (Factory so new instances can be created if needed, or singleton if app-wide state is desired. Using Factory for BLoC is standard unless it's a global app auth state, which we want here to check login status globally).
  // Actually, we'll register it as a Factory, but provide it globally via MultiBlocProvider.
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(authRepo: sl<AuthRepo>()),
  );
}
