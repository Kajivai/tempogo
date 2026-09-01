import 'package:equatable/equatable.dart';
import 'package:tempogo/core/utils/status_util.dart';

class ForgotPasswordState extends Equatable {
  final int? otpCode;
  final StatusUtil? status;
  final String? message, email;
  final bool? success, resetPassword, isVisible, navigator;
  const ForgotPasswordState({
    this.otpCode,
    this.message,
    this.status = StatusUtil.none,
    this.success,
    this.email,
    this.resetPassword = false,
    this.isVisible = false,
    this.navigator = false,
  });
  ForgotPasswordState copyWith({
    int? otpCode,
    StatusUtil? status,
    String? message,
    String? email,
    bool? success,
    bool? resetPassword,
    bool? isVisible,
    bool? navigator,
  }) {
    return ForgotPasswordState(
      otpCode: otpCode ?? this.otpCode,
      status: status ?? this.status,
      message: message ?? this.message,
      success: success ?? this.success,
      email: email ?? this.email,
      resetPassword: resetPassword ?? this.resetPassword,
      isVisible: isVisible ?? this.isVisible,
      navigator: navigator ?? this.navigator,
    );
  }

  @override
  List<Object?> get props => [
    otpCode,
    status,
    message,
    success,
    email,
    resetPassword,
    isVisible,
    navigator,
  ];
}
