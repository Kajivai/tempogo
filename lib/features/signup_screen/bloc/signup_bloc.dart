import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tempogo/core/network/network_service.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_event.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_state.dart';
import 'package:tempogo/features/signup_screen/service/signup_service.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  final SignupService signupService;
  SignupBloc(this.signupService) : super(SignupState()) {
    on<ChooseUserTypeEvent>(_chooseUserType);
    on<UpdateUiEvent>(_updateUi);
    on<PasswordVisibilityEventButton>(_visibility);
    on<CheckBoxEvent>(_updateCheckBox);
    on<AddImageButton>(_addProductImage);
    on<CreateAccountButton>(_createAccount);
  }
  void _chooseUserType(ChooseUserTypeEvent event, Emitter<SignupState> emit) {
    emit(
      state.copyWith(
        selectedIndex: event.selectedIndex,
        userType: event.userType,
      ),
    );
  }

  void _updateUi(UpdateUiEvent event, Emitter<SignupState> emit) {
    emit(state.copyWith(page: event.page! + 1));
  }

  void _visibility(
    PasswordVisibilityEventButton event,
    Emitter<SignupState> emit,
  ) {
    emit(state.copyWith(isVisible: event.isVisible));
  }

  void _updateCheckBox(CheckBoxEvent event, Emitter<SignupState> emit) {
    emit(state.copyWith(isChecked: event.isChecked));
  }

  void _addProductImage(AddImageButton event, Emitter<SignupState> emit) async {
    File? _imageFile;
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      _imageFile = File(pickedFile.path);
      emit(state.copyWith(imgUploadStatus: StatusUtil.loading));
      final uploadResponse = await signupService.addProductImage(_imageFile);
      if (uploadResponse.success) {
        emit(
          state.copyWith(
            message: uploadResponse.message,
            imgUploadStatus: StatusUtil.success,
            imgUrl: uploadResponse.data!,
          ),
        );
      } else {
        emit(
          state.copyWith(
            message: uploadResponse.message,
            imgUploadStatus: StatusUtil.error,
          ),
        );
      }
    }
  }

  void _createAccount(
    CreateAccountButton event,
    Emitter<SignupState> emit,
  ) async {
    emit(state.copyWith(status: StatusUtil.loading));
    event.signupRequestModel!.fcm_token = NetworkService.fcmToken!;
    ApiResponse response = await signupService.createAccount(
      event.signupRequestModel!,
    );
    if (response.success) {
      emit(
        state.copyWith(
          status: StatusUtil.success,
          message: response.message,
          signupRequestModel: response.data,
          page: 0,
        ),
      );
    } else {
      emit(state.copyWith(status: StatusUtil.error, message: response.message));
    }
  }
}
