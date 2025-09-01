import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:lekhapal/app/presentation/views/dashboard.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedSplashScreen(splash: Center(
          child: LottieBuilder.asset("assets/media/video/Logo-1-animated.json"),
    ),
        backgroundColor: Color(0xFF203A50),
        splashIconSize: 400,
        // duration: 15,
        // animationDuration: Duration(milliseconds: 1900),
        nextScreen: Dashboard());
  }
}
