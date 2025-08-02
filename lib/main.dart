import 'package:ayurscan/history_screen.dart';
import 'package:ayurscan/home_page.dart';
import 'package:ayurscan/nearby_hospitals_screen.dart';
import 'package:ayurscan/settings_screen.dart';
import 'package:ayurscan/splash_screen.dart';
import 'package:ayurscan/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    cameras = await availableCameras();
  } catch (e) {
    // Log error for debugging
    debugPrint('Camera initialization failed: $e');
    cameras = [];
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final CameraDescription? firstCamera = cameras.isNotEmpty
        ? cameras.first
        : null;

    return MaterialApp(
      title: 'AyurScan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true, // Enable Material 3 for modern design
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/home': (context) {
          if (firstCamera == null) {
            return const Scaffold(
              body: Center(child: Text('No camera found on this device')),
            );
          }
          return HomePage(camera: firstCamera);
        },
        '/history': (context) => const HistoryScreen(),
        '/hospitals': (context) => const NearbyHospitalsScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
