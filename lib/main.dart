import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:socksproject/screens/bottom_navigation.dart';
import 'package:socksproject/screens/splash_screen.dart';
import 'package:socksproject/widgets/ip_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await IpRepository().load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(useMaterial3: false),
      home: AnimatedSplashScreen(
        splash: AnimateSplash(),
        nextScreen: BottomNavScreen(),
        splashIconSize: double.infinity,
        backgroundColor: Colors.white,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
