import 'dart:io';

import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/features/signup_screen/model/signup_request_model.dart';

abstract class SignupService {
  Future<ApiResponse<String>> addProductImage(File img);
  Future<ApiResponse<String>> createAccount(SignupRequestModel userInfo);
}
