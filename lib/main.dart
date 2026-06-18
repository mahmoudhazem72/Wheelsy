import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// TODO: Run 'flutterfire configure' to generate firebase_options.dart
import 'package:wheelsy_version1_app/firebase_options.dart'; 
import 'package:wheelsy_version1_app/Core/services/service_locator.dart';
import 'package:wheelsy_version1_app/Features/Auth/presentation/manager/auth_bloc/auth_bloc.dart';
import 'package:wheelsy_version1_app/Core/constants/app_constants.dart';
import 'package:wheelsy_version1_app/Core/routing/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  setupServiceLocator();

  runApp(const Wheelsy());
}

class Wheelsy extends StatelessWidget {
  const Wheelsy({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<AuthBloc>(),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        routerConfig: AppRouter.appRouter,
      ),
    );
  }
}
