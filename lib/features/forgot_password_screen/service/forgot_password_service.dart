import 'package:tempogo/core/response/api_response.dart';

abstract class ForgotPasswordService {
  Future<ApiResponse<int>> sendOTP(String email);
  Future<ApiResponse<String>> updatePassoword(String password);
}
