import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/features/login_screen/model/login_request_model.dart';

abstract class LoginService {
  Future<ApiResponse<LoginRequestModel>> login(LoginRequestModel loginData);
}
