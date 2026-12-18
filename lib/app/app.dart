import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'bindings/visits_binding.dart';
import 'routes/app_routes.dart';
import '../presentation/screens/add_visit_screen.dart';
import '../presentation/screens/todays_visits_screen.dart';
import '../core/theme/app_theme.dart';

class WorksWithoutSignalApp extends StatelessWidget {
  const WorksWithoutSignalApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'Waymark',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    initialBinding: VisitsBinding(),
    initialRoute: AppRoutes.today,
    getPages: [
      GetPage(name: AppRoutes.today, page: () => const TodaysVisitsScreen()),
      GetPage(name: AppRoutes.add, page: () => const AddVisitScreen()),
    ],
  );
}

class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({required this.error, super.key});

  final Object error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.storage_rounded, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Local storage could not be opened.',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text('$error', textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    ),
  );
}
