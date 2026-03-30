import 'package:codingskuy_ab_testing/firebase_options.dart';
import 'package:codingskuy_ab_testing/screens/feature_page.dart';
import 'package:codingskuy_ab_testing/screens/game_page.dart';
import 'package:codingskuy_ab_testing/screens/home_screen.dart';
import 'package:codingskuy_ab_testing/services/ab_testing_service.dart';
import 'package:firebase_core/firebase_core.dart' show Firebase;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'helper/app_theme.dart';

Future<void> main() async {
  // Ensure that Flutter bindings are initialized before any asynchronous operations
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Initialize Firebase with the default options for the current platform
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize the A/B testing service to fetch remote config values before running the app
  await ABTestingService.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',

      routes: <String, WidgetBuilder>{
        '/': (BuildContext context) => const HomeScreen(),
        '/wellcome': (BuildContext context) => const WelcomePage(),
        '/game': (BuildContext context) => const GamePage()
      },
      theme: ThemeData(
        primaryColor: AppTheme.primary,
        primaryColorDark: AppTheme.primaryDark,
        textTheme: GoogleFonts.acmeTextTheme().copyWith(
            displayMedium: GoogleFonts.ubuntuMono(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            )),
        buttonTheme: ButtonThemeData(
          buttonColor: AppTheme.accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textTheme: ButtonTextTheme.primary,
        ), colorScheme: ColorScheme.fromSwatch().copyWith(secondary: AppTheme.accent),
      ),
      // home: const HomeScreen(),
    );
  }
}