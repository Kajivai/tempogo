import 'package:tempogo/core/response/api_response.dart';

abstract class NotificationService {
  Future<ApiResponse> rejectRideRequest(String reqId);
  Future<ApiResponse> acceptRideRequest(String reqId);
}
