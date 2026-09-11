import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tempogo/core/utils/injection_container.dart';
import 'package:tempogo/core/utils/location.dart';
import 'package:tempogo/features/forgot_password_screen/bloc/forgot_password_bloc.dart';
import 'package:tempogo/features/forgot_password_screen/presentation/forgot_password_page.dart';
import 'package:tempogo/features/forgot_password_screen/service/forgot_password_service.dart';
import 'package:tempogo/features/home_screen/bloc/home_bloc.dart';
import 'package:tempogo/features/home_screen/presentation/home_page.dart';
import 'package:tempogo/features/home_screen/service/home_service.dart';
import 'package:tempogo/features/login_screen/bloc/login_bloc.dart';
import 'package:tempogo/features/login_screen/presentation/login_page.dart';
import 'package:tempogo/features/login_screen/service/login_service.dart';
import 'package:tempogo/features/onboarding_screen/bloc/onboarding_bloc.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_bloc.dart';
import 'package:tempogo/features/signup_screen/presentation/signup_page.dart';
import 'package:tempogo/features/signup_screen/service/signup_service.dart';
import 'package:tempogo/features/splash_screen/presentation/splash_screen.dart';

void main() async {
  // await GoogleSignIn.instance.initialize(
  //   serverClientId:
  //       '130412976513-tqk4tan5egclb7532iot8006r0tk508b.apps.googleusercontent.com',
  // );
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator();
  await getLocation();
  runApp(const MyApp());
}

Position? locationResponse;
getLocation() async {
  locationResponse = await Location.determinePosition();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (BuildContext context) => OnboardingBloc()),
        BlocProvider(
          create: (BuildContext context) => LoginBloc(getIt<LoginService>()),
        ),
        BlocProvider(
          create: (BuildContext context) => SignupBloc(getIt<SignupService>()),
        ),
        BlocProvider(
          create: (BuildContext context) =>
              ForgotPasswordBloc(getIt<ForgotPasswordService>()),
        ),
        BlocProvider(
          create: (BuildContext context) =>
              HomeBloc(getIt<HomeService>(), getIt()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
        home: SplashScreen(),
      ),
    );
  }
}
