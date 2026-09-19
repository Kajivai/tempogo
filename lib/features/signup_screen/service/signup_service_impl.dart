import 'dart:io';

import 'package:tempogo/core/network/dio_http.dart';
import 'package:tempogo/core/network/network_service.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/api_const.dart';
import 'package:tempogo/features/signup_screen/model/signup_request_model.dart';
import 'package:tempogo/features/signup_screen/service/signup_service.dart';

class SignupServiceImpl extends SignupService {
  final DioHttp dioHttp;
  SignupServiceImpl(this.dioHttp);
  @override
  Future<ApiResponse<String>> addProductImage(File img) async {
    final response = await dioHttp.uploadToCloudinary(
      filePath: img.path,
      folder: "/ecommerce/products/",
    );
    return ApiResponse<String>(
      success: response.success,
      message: response.message,
      type: response.type,
      data: response.data != null
          ? response.data['secure_url'].toString()
          : null,
    );
  }

  @override
  Future<ApiResponse<String>> createAccount(SignupRequestModel userInfo) async {
    final response = await dioHttp.post(
      url: ApiConst.registerUser,
      data: userInfo.toJson(),
    );
    return ApiResponse<String>(
      success: response.success,
      message: response.message,
      type: response.type,
    );
  }
}
