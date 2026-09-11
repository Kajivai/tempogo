import 'package:dio/dio.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/api_status.dart';

class DioHttp {
  final Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {"Content-Type": "application/json"},
    ),
  );

  Future<ApiResponse<dynamic>> post({
    required String url,
    dynamic data,
    String? token,
  }) async {
    try {
      Response response = await dio.post(
        url,
        data: data,
        options: _options(token),
      );
      return _successResponse(response);
    } on DioException catch (e) {
      return _errorResponse(e);
    }
  }

  /// GET
  Future<ApiResponse<dynamic>> get({required String url, String? token}) async {
    try {
      Response response = await dio.get(url, options: _options(token));

      return _successResponse(response);
    } on DioException catch (e) {
      return _errorResponse(e);
    }
  }

  /// PUT
  Future<ApiResponse<dynamic>> put({
    required String url,
    dynamic data,
    String? token,
  }) async {
    try {
      Response response = await dio.put(
        url,
        data: data,
        options: _options(token),
      );
      return _successResponse(response);
    } on DioException catch (e) {
      return _errorResponse(e);
    }
  }

  /// DELETE
  Future<ApiResponse<dynamic>> delete({
    required String url,
    dynamic data,
    String? token,
  }) async {
    try {
      Response response = await dio.delete(
        url,
        data: data,
        options: _options(token),
      );
      return _successResponse(response);
    } on DioException catch (e) {
      return _errorResponse(e);
    }
  }

  Future<ApiResponse<dynamic>> uploadToCloudinary({
    required String filePath,
    required String folder,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(filePath),
        "upload_preset": "skillrift_upload",
        "folder": folder,
      });

      final response = await dio.post(
        "https://api.cloudinary.com/v1_1/dwpf6ngse/auto/upload",
        data: formData,
      );

      return ApiResponse(
        type: ApiStatus.success,
        success: true,
        message: "Upload successful",
        data: response.data, // <-- Cloudinary JSON
      );
    } on DioException catch (e) {
      return ApiResponse(
        type: ApiStatus.error,
        success: false,
        message: e.response?.data?.toString() ?? e.message ?? "Upload failed",
      );
    }
  }

  /// GET Location
  final Dio dioForLocation = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {"User-Agent": "tempogo-app/1.0 (dipen@gmail.com)"},
    ),
  );
  Future<ApiResponse<dynamic>> getRouting({required String searchText}) async {
    try {
      final encodedLocation = Uri.encodeComponent(searchText);
      Response response = await dioForLocation.get(
        "https://nominatim.openstreetmap.org/search?q=$encodedLocation&format=json&addressdetails=1&limit=5",
      );

      return ApiResponse(
        type: ApiStatus.success,
        success: true,
        message: "Place Found",
        data: response.data,
      );
    } on DioException catch (e) {
      return ApiResponse(
        type: ApiStatus.error,
        success: false,
        message:
            e.response?.data?.toString() ?? e.message ?? "Place not found.",
      );
    }
  }

  ApiResponse<dynamic> _successResponse(Response response) {
    return ApiResponse(
      type: ApiStatus.success,
      success: true,
      message: response.data["message"] ?? "",
      data: response.data["data"],
    );
  }

  ApiResponse<dynamic> _errorResponse(DioException e) {
    return ApiResponse(
      type: ApiStatus.error,
      success: false,
      message: e.response?.data["message"] ?? "Something went wrong",
    );
  }

  Options _options(String? token) {
    return Options(
      headers: {if (token != null) "Authorization": "Bearer $token"},
    );
  }
}
