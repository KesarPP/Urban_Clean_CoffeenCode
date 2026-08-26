import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/dashboard_screen.dart';
import 'screens/report_issue_screen.dart';
import 'screens/track_complaint_screen.dart';
import 'screens/activities_screen.dart';
import 'screens/education_screen.dart';
import 'screens/login_screen.dart';
import 'screens/impact_screen.dart';
import 'screens/splash_screen.dart';
import 'config/app_config.dart';
import 'services/theme_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool firebaseEnabled = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseEnabled = true;
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
    firebaseEnabled = false;
  }
  
  AppConfig.firebaseAvailable = firebaseEnabled;
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeService(),
      child: WasteManagementApp(isFirebaseEnabled: firebaseEnabled),
    ),
  );
}

class WasteManagementApp extends StatelessWidget {
  final bool isFirebaseEnabled;

  WasteManagementApp({super.key, required this.isFirebaseEnabled}) {
    AppConfig.firebaseAvailable = isFirebaseEnabled;
  }

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    
    return MaterialApp(
      title: 'UrbanClean',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getLightTheme(),
      darkTheme: AppTheme.getDarkTheme(),
      themeMode: themeService.themeMode,
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/': (context) => const DashboardScreen(),
        '/report': (context) => const ReportIssueScreen(),
        '/track': (context) => const TrackComplaintScreen(),
        '/activities': (context) => const ActivitiesScreen(),
        '/education': (context) => const EducationScreen(),
        '/impact': (context) => const ImpactScreen(),
      },
    );
  }
}

class TrackAndHistoryScreen extends StatelessWidget {
  const TrackAndHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const TrackComplaintScreen(); // Re-use the existing tracking screen
  }
}

// Temporary Placeholders for remaining screens

class ImpactPlaceholder extends StatelessWidget {
  const ImpactPlaceholder({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Impact")),
      body: const Center(child: Text("Impact & Rewards Screen")),
    );
  }
}
