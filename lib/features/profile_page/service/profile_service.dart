import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/features/profile_page/model/logout_model.dart';

abstract class ProfileService {
  Future<ApiResponse<String>> logout(LogoutModel info);
}
