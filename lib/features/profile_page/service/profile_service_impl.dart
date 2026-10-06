import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:tempogo/core/network/dio_http.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/api_const.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/features/profile_page/model/logout_model.dart';
import 'package:tempogo/features/profile_page/service/profile_service.dart';

class ProfileServiceImpl extends ProfileService {
  final DioHttp dioHttp;
  ProfileServiceImpl(this.dioHttp);
  @override
  Future<ApiResponse<String>> logout() async {
    final token = await FirebaseMessaging.instance.getToken();
    final response = await dioHttp.post(
      url: ApiConst.logout,
      data: {'fcm_token': token},
      token: await LocalStorage.getString(LocalStorage.token),
    );
    return ApiResponse<String>(
      success: response.success,
      message: response.message,
    );
  }
}
