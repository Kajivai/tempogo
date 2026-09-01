import 'package:tempogo/core/network/dio_http.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/features/forgot_password_screen/service/forgot_password_service.dart';

class ForgotPasswordServiceImpl extends ForgotPasswordService {
  final DioHttp dioHttp;
  ForgotPasswordServiceImpl(this.dioHttp);
  @override
  Future<ApiResponse<int>> sendOTP(String email) async {
    final response = await dioHttp.post(url: "", data: email);
    return ApiResponse<int>(
      success: response.success,
      message: response.message,
      type: response.type,
      data: response.data,
    );
  }

  @override
  Future<ApiResponse<String>> updatePassoword(String password) async {
    final response = await dioHttp.put(url: "", data: password);
    return ApiResponse<String>(
      success: response.success,
      message: response.message,
      type: response.type,
      data: response.data,
    );
  }
}
