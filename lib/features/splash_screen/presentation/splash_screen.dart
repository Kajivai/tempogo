import 'package:flutter/material.dart';
import 'package:tempogo/core/routes/routes.dart';
import 'package:tempogo/core/routes/routes_generator.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/core/utils/path.dart';
import 'package:tempogo/features/onboarding_screen/presentation/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    checkUser();
    super.initState();
  }

  checkUser() async {
    bool isNotNewUser = await LocalStorage.getBool(LocalStorage.onboard);
    Future.delayed(Duration(seconds: 3), () {
      RoutesGenerator.navigateToPageWithoutStack(
        context,
        isNotNewUser ? Routes.loginRoutes : Routes.onboardingRoutes,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: Center(
            child: Image.asset(
              introImg,
              fit: BoxFit.contain,
              height: 400,
              width: 400,
            ),
          ),
        ),
      ),
    );
  }
}
