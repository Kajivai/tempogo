import 'package:tempogo/core/utils/api_status.dart';
import 'package:tempogo/core/utils/network_status.dart';

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final ApiStatus type;
  final NetworkStatus? networkStatus;

  ApiResponse({
    required this.success,
    required this.message,
    required this.type,
    this.networkStatus,
    this.data,
  });
}
