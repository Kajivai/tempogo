import 'package:equatable/equatable.dart';
import 'package:tempogo/features/login_screen/model/login_request_model.dart';

class LoginEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class PasswordVisibilityEventButton extends LoginEvent {}

class LoginButtonEvent extends LoginEvent {
  final LoginRequestModel? loginRequestModel;
  LoginButtonEvent(this.loginRequestModel);
  @override
  List<Object?> get props => [loginRequestModel];
}

class LoginWithGoogleEvent extends LoginEvent {}
