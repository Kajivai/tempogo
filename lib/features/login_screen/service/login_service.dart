import 'package:firebase_auth/firebase_auth.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/features/login_screen/model/login_request_model.dart';
import 'package:tempogo/features/login_screen/model/login_respond_model.dart';

abstract class LoginService {
  Future<ApiResponse<LoginRespondModel>> login(LoginRequestModel loginData);
  Future<User?> signInWithGoogle();
}
