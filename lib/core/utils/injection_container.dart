import 'package:get_it/get_it.dart';
import 'package:tempogo/core/network/dio_http.dart';
import 'package:tempogo/core/network/ride_event_bus.dart';
import 'package:tempogo/core/network/websocket.dart';
import 'package:tempogo/features/forgot_password_screen/bloc/forgot_password_bloc.dart';
import 'package:tempogo/features/forgot_password_screen/service/forgot_password_service.dart';
import 'package:tempogo/features/forgot_password_screen/service/forgot_password_service_impl.dart';
import 'package:tempogo/features/home_screen/bloc/home_bloc.dart';
import 'package:tempogo/features/home_screen/service/home_service.dart';
import 'package:tempogo/features/home_screen/service/home_service_impl.dart';
import 'package:tempogo/features/login_screen/bloc/login_bloc.dart';
import 'package:tempogo/features/login_screen/service/login_service.dart';
import 'package:tempogo/features/login_screen/service/login_service_impl.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_bloc.dart';
import 'package:tempogo/features/notification_screen/service/notification_service.dart';
import 'package:tempogo/features/notification_screen/service/notification_service_impl.dart';
import 'package:tempogo/features/profile_page/bloc/profile_bloc.dart';
import 'package:tempogo/features/profile_page/service/profile_service.dart';
import 'package:tempogo/features/profile_page/service/profile_service_impl.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_bloc.dart';
import 'package:tempogo/features/signup_screen/service/signup_service.dart';
import 'package:tempogo/features/signup_screen/service/signup_service_impl.dart';

final getIt = GetIt.instance;
Future<void> setupLocator() async {
  //core
  getIt.registerLazySingleton<DioHttp>(() => DioHttp());
  getIt.registerLazySingleton<Websocket>(() => Websocket());
  //service
  getIt.registerLazySingleton<LoginService>(() => LoginServiceImpl(getIt()));
  getIt.registerLazySingleton<SignupService>(() => SignupServiceImpl(getIt()));
  getIt.registerLazySingleton<ForgotPasswordService>(
    () => ForgotPasswordServiceImpl(getIt()),
  );
  getIt.registerLazySingleton<HomeService>(() => HomeServiceImpl(getIt()));
  getIt.registerLazySingleton<NotificationService>(
    () => NotificationServiceImpl(getIt()),
  );
  getIt.registerLazySingleton<ProfileService>(
    () => ProfileServiceImpl(getIt()),
  );

  //bloc
  getIt.registerFactory<LoginBloc>(() => LoginBloc(getIt()));
  getIt.registerFactory<SignupBloc>(() => SignupBloc(getIt()));
  getIt.registerFactory<ForgotPasswordBloc>(() => ForgotPasswordBloc(getIt()));
  getIt.registerFactory<ProfileBloc>(() => ProfileBloc(getIt()));
  getIt.registerLazySingleton<RideEventBus>(() => RideEventBus());
  getIt.registerFactory<HomeBloc>(() => HomeBloc(getIt(), getIt(), getIt()));
  getIt.registerLazySingleton<NotificationBloc>(
    () => NotificationBloc(getIt(), getIt()),
  );
}
