import 'package:equatable/equatable.dart';

class ForgotPasswordEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SendOTPEventButton extends ForgotPasswordEvent {
  final String? email;
  SendOTPEventButton({required this.email});
  @override
  List<Object?> get props => [email];
}

class VerifyOTPEvent extends ForgotPasswordEvent {
  final String? otp;
  VerifyOTPEvent({this.otp});
  @override
  List<Object?> get props => [otp];
}

class UpdatePasswordEventButton extends ForgotPasswordEvent {
  final String? newPassword, confirmPassword;
  UpdatePasswordEventButton({this.newPassword, this.confirmPassword});
  @override
  List<Object?> get props => [newPassword, confirmPassword];
}
