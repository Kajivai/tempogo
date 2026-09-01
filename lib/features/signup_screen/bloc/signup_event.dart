import 'package:equatable/equatable.dart';
import 'package:tempogo/features/signup_screen/model/signup_request_model.dart';

class SignupEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class ChooseUserTypeEvent extends SignupEvent {
  final int? selectedIndex;
  final String? userType;
  ChooseUserTypeEvent({this.selectedIndex, this.userType});
  @override
  List<Object?> get props => [selectedIndex, userType];
}

class UpdateUiEvent extends SignupEvent {
  final int? page;
  UpdateUiEvent({this.page});
  @override
  List<Object?> get props => [page];
}

class PasswordVisibilityEventButton extends SignupEvent {
  final bool? isVisible;
  PasswordVisibilityEventButton(this.isVisible);
  @override
  List<Object?> get props => [isVisible];
}

class CheckBoxEvent extends SignupEvent {
  final bool? isChecked;
  CheckBoxEvent(this.isChecked);
  @override
  List<Object?> get props => [isChecked];
}

class AddImageButton extends SignupEvent {
  @override
  List<Object?> get props => [];
}

class CreateAccountButton extends SignupEvent {
  final SignupRequestModel? signupRequestModel;
  CreateAccountButton(this.signupRequestModel);
  @override
  List<Object?> get props => [signupRequestModel];
}
