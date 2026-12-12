import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart'; // dibuat otomatis oleh perintah: flutterfire configure
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'widgets/logo_mark.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.init();
  runApp(const TreatYourSkinApp());
}

class TreatYourSkinApp extends StatelessWidget {
  const TreatYourSkinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TreatYourSkin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Otomatis pindah ke Home saat login dan ke Login saat logout
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: LogoMark(size: 84)));
          }
          return snap.hasData ? const HomeScreen() : const LoginScreen();
        },
      ),
    );
  }
}
