import 'package:flutter/material.dart';
import 'package:tempogo/core/routes/routes.dart';
import 'package:tempogo/features/forgot_password_screen/presentation/forgot_password_page.dart';
import 'package:tempogo/features/home_screen/presentation/home_page.dart';
import 'package:tempogo/features/login_screen/presentation/login_page.dart';
import 'package:tempogo/features/notification_screen/presentation/notification_page.dart';
import 'package:tempogo/features/onboarding_screen/presentation/onboarding_screen.dart';
import 'package:tempogo/features/profile_page/presentation/profile_page.dart';
import 'package:tempogo/features/signup_screen/presentation/signup_page.dart';

class RoutesGenerator {
  static void navigateToPage(
    BuildContext context,
    String route, {
    dynamic arguments,
  }) {
    Navigator.push(
      context,
      generateRoute(RouteSettings(name: route, arguments: arguments)),
    );
  }

  static void navigateToPageWithoutStack(
    BuildContext context,
    String route, {
    dynamic arguments,
  }) {
    Navigator.pushAndRemoveUntil(
      context,
      generateRoute(RouteSettings(name: route, arguments: arguments)),
      (route) => false,
    );
  }

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.onboardingRoutes:
        return MaterialPageRoute(builder: (_) => OnboardingScreen());
      case Routes.loginRoutes:
        return MaterialPageRoute(builder: (_) => LoginPage());
      case Routes.signupRoutes:
        return MaterialPageRoute(builder: (_) => SignupPage());
      case Routes.forgotPasswordRoutes:
        return MaterialPageRoute(builder: (_) => ForgotPasswordPage());
      case Routes.homeRoutes:
        return MaterialPageRoute(builder: (_) => HomePage());
      case Routes.notificationPageRoute:
        return MaterialPageRoute(builder: (_) => NotificationPage());
      case Routes.profilePageRoute:
        return MaterialPageRoute(builder: (_) => ProfilePage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
