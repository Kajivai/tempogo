import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/login_screen/bloc/login_event.dart';
import 'package:tempogo/features/login_screen/bloc/login_state.dart';
import 'package:tempogo/features/login_screen/service/login_service.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginService loginService;
  LoginBloc(this.loginService) : super(LoginState()) {
    on<PasswordVisibilityEventButton>(_visibility);
    on<LoginButtonEvent>(_login);
    // on<LoginWithGoogleEvent>(_loginWithGoogle);
  }
  // password visibility
  void _visibility(
    PasswordVisibilityEventButton event,
    Emitter<LoginState> emit,
  ) {
    if (state.isVisible == false) {
      emit(state.copyWith(isVisible: true));
    } else {
      emit(state.copyWith(isVisible: false));
    }
  }

  // login with google
  // void _loginWithGoogle(LoginWithGoogleEvent event, Emitter<LoginState> emit) {
  //   emit(state.copyWith(status: StatusUtil.loading));
  //   Future<User?> signInWithGoogle() async {
  //     try {
  //       final GoogleSignInAccount googleUser = await GoogleSignIn.instance
  //           .authenticate();

  //       final GoogleSignInAuthentication googleAuth = googleUser.authentication;

  //       final AuthCredential credential = GoogleAuthProvider.credential(
  //         idToken: googleAuth.idToken,
  //       );

  //       final UserCredential userCredential = await FirebaseAuth.instance
  //           .signInWithCredential(credential);

  //       return userCredential.user;
  //     } catch (e) {
  //       print('Auth Error: ${e}');
  //       return null;
  //     } on GoogleSignInException catch (e) {
  //       print('Google Sign-In Error: ${e.code}');
  //       print(e.description);
  //       return null;
  //     } catch (e) {
  //       print('Error: $e');
  //       return null;
  //     }
  //   }
  // }

  // login
  void _login(LoginButtonEvent event, Emitter<LoginState> emit) async {
    emit(state.copyWith(status: StatusUtil.loading));
    final response = await loginService.login(event.loginRequestModel!);
    if (response.success) {
      LocalStorage.saveString(LocalStorage.token, response.data!.token!);
      LocalStorage.saveBool(LocalStorage.isLoggedIn, true);
      LocalStorage.saveString(LocalStorage.role, response.data!.role!);
      emit(
        state.copyWith(
          status: StatusUtil.success,
          message: response.message,
          responseData: response.data,
          success: response.success,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: StatusUtil.error,
          message: response.message,
          success: response.success,
        ),
      );
    }
  }
}
