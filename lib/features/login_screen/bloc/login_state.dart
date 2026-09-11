import 'package:equatable/equatable.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/login_screen/model/login_request_model.dart';
import 'package:tempogo/features/login_screen/model/login_respond_model.dart';

class LoginState extends Equatable {
  final bool? isVisible, success;
  final String? message;
  final StatusUtil? status;
  final LoginRespondModel? responseData;
  const LoginState({
    this.isVisible = false,
    this.message,
    this.status = StatusUtil.none,
    this.success,
    this.responseData,
  });

  LoginState copyWith({
    bool? isVisible,
    bool? success,
    StatusUtil? status,
    String? message,
    LoginRespondModel? responseData,
  }) {
    return LoginState(
      isVisible: isVisible ?? this.isVisible,
      status: status ?? this.status,
      success: success ?? this.success,
      message: message ?? this.message,
      responseData: responseData ?? this.responseData,
    );
  }

  @override
  List<Object?> get props => [
    isVisible,
    status,
    success,
    message,
    responseData,
  ];
}
