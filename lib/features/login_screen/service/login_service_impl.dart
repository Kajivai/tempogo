import 'package:tempogo/core/network/dio_http.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/features/login_screen/model/login_request_model.dart';
import 'package:tempogo/features/login_screen/service/login_service.dart';

class LoginServiceImpl extends LoginService {
  final DioHttp dioHttp;
  LoginServiceImpl(this.dioHttp);
  @override
  Future<ApiResponse<LoginRequestModel>> login(
    LoginRequestModel loginData,
  ) async {
    final response = await dioHttp.post(url: "", data: loginData.toJson());
    return ApiResponse<LoginRequestModel>(
      success: response.success,
      message: response.message,
      type: response.type,
      data: response.data != null
          ? LoginRequestModel.fromJson(response.data)
          : null,
    );
  }
}
