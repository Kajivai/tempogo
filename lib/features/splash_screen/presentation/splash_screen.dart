import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tempogo/core/routes/routes.dart';
import 'package:tempogo/core/routes/routes_generator.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/features/home_screen/bloc/home_bloc.dart';
import 'package:tempogo/features/home_screen/bloc/home_event.dart';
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
    bool isExpired = false;

    if (isNotNewUser) {
      isExpired = await isTokenExpired();
    }

    Future.delayed(const Duration(seconds: 1), () {
      if (!isNotNewUser) {
        RoutesGenerator.navigateToPageWithoutStack(
          context,
          Routes.onboardingRoutes,
        );
      } else if (isExpired) {
        RoutesGenerator.navigateToPageWithoutStack(context, Routes.loginRoutes);
      } else {
        RoutesGenerator.navigateToPageWithoutStack(context, Routes.homeRoutes);
        // Restore any in-progress ride state (polyline, acceptedId, etc.)
        // after the home page has mounted. We post it as a microtask so
        // HomeBloc is definitely listening before the event fires.
        Future.microtask(() {
          context.read<HomeBloc>().add(RestoreActiveRideEvent());
        });
      }
    });
  }

  Future<bool> isTokenExpired() async {
    String token = await LocalStorage.getString(LocalStorage.token);

    if (token.isEmpty) return true; // FIXED

    final parts = token.split('.');
    if (parts.length != 3) return true;

    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final payloadMap = json.decode(payload);

      final exp = payloadMap['exp'];
      if (exp == null) return true;

      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);

      return DateTime.now().isAfter(expiryDate);
    } catch (e) {
      debugPrint("Token decode error: $e");
      return true;
    }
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
