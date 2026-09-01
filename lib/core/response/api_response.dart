import 'package:tempogo/core/utils/api_status.dart';

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final ApiStatus type;

  ApiResponse({
    required this.success,
    required this.message,
    required this.type,
    this.data,
  });
}
