import 'package:tempogo/core/network/dio_http.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/api_const.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/features/notification_screen/service/notification_service.dart';

class NotificationServiceImpl extends NotificationService {
  final DioHttp dioHttp;
  NotificationServiceImpl(this.dioHttp);

  @override
  Future<ApiResponse<dynamic>> rejectRideRequest(String reqId) async {
    final response = await dioHttp.post(
      url: ApiConst.rejectRide,
      token: await LocalStorage.getString(LocalStorage.token),
      data: {"request_id": reqId},
    );
    return ApiResponse(success: response.success, message: response.message);
  }

  @override
  Future<ApiResponse<dynamic>> acceptRideRequest(String reqId) async {
    final response = await dioHttp.post(
      url: ApiConst.acceptRide,
      token: await LocalStorage.getString(LocalStorage.token),
      data: {"request_id": reqId},
    );
    // Keep `data`: it carries the pickup/destination the rider needs to
    // generate the route right after accepting.
    return ApiResponse(
      success: response.success,
      message: response.message,
      data: response.data,
    );
  }
}
