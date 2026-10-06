import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tempogo/core/network/network_service.dart';
import 'package:tempogo/core/network/ride_event_bus.dart';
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
import 'package:tempogo/features/notification_screen/bloc/notification_bloc.dart';
import 'package:tempogo/features/notification_screen/service/notification_service.dart';
import 'package:tempogo/features/onboarding_screen/bloc/onboarding_bloc.dart';
import 'package:tempogo/features/profile_page/bloc/profile_bloc.dart';
import 'package:tempogo/features/profile_page/service/profile_service.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_bloc.dart';
import 'package:tempogo/features/signup_screen/presentation/signup_page.dart';
import 'package:tempogo/features/signup_screen/service/signup_service.dart';
import 'package:tempogo/features/splash_screen/presentation/splash_screen.dart';
import 'package:tempogo/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GoogleSignIn.instance.initialize(
    serverClientId:
        '967322180487-ki4g5thuui2v7vp2aebks131f89nkc8c.apps.googleusercontent.com',
  );
  setupLocator();
  await getLocation();
  runApp(const MyApp());
}

Position? locationResponse;
getLocation() async {
  locationResponse = await Location.determinePosition();
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    initializeFirebaseNotifications();
  }

  final NetworkService service = NetworkService();
  Future<void> initializeFirebaseNotifications() async {
    await service.initNotifications();
    await service.createNotificationChannel();
    await service.notificationsPermission();
    service.configureFirebaseMessaging();
  }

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
          lazy: false,
          create: (BuildContext context) =>
              HomeBloc(getIt<HomeService>(), getIt(), getIt<RideEventBus>()),
        ),
        BlocProvider(create: (_) => getIt<NotificationBloc>()),
        BlocProvider(
          create: (BuildContext context) =>
              ProfileBloc(getIt<ProfileService>()),
        ),
      ],
      child: MaterialApp(
        navigatorKey: service.firebaseNavigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
        home: SplashScreen(),
      ),
    );
  }
}
