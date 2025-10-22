import 'package:celeb_ride/components/main_layout.dart';
import 'package:celeb_ride/pages/confirmrequestride_page.dart';
import 'package:celeb_ride/pages/confirmscheduleride_page.dart';
import 'package:celeb_ride/pages/landing_page.dart';
import 'package:celeb_ride/pages/login_or_register_page.dart';
import 'package:celeb_ride/pages/schedulehistory_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'firebase_options.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await supabase.Supabase.initialize(
    url: 'https://iviynqmkasgoovizxphz.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Iml2aXlucW1rYXNnb292aXp4cGh6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTEyOTI4MzAsImV4cCI6MjA2Njg2ODgzMH0.COdS9NIRheG5A8JiWw9FOZ8qD_RORgaG5hs3JcjDMxg',
  );

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CelebRide',
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Show loading while checking auth state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // User is logged in
          if (snapshot.hasData) {
            return const MainLayout();
          }

          // User is not logged in
          return const LandingPage();
        },
      ),
      routes: {
        '/SigninPage': (context) => const LoginOrRegisterPage(),
        '/ConfirmRequestRidePage': (context) => ConfirmRequestRidePage(),
        '/ConfirmScheduleRidePage': (context) => ConfirmscheduleridePage(),
        '/schedulehistory': (context) => const SchedulehistoryPage(),
      },
    );
  }
}
