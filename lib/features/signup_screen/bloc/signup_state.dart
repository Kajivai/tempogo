import 'package:equatable/equatable.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/signup_screen/model/signup_request_model.dart';

class SignupState extends Equatable {
  final int? selectedIndex, page;
  final String? userType, message, imgUrl;
  final StatusUtil? status;
  final bool? isVisible, isChecked;
  final SignupRequestModel? signupRequestModel;
  final StatusUtil? imgUploadStatus;
  SignupState({
    this.selectedIndex = 0,
    this.page = 0,
    this.userType = "PASSENGER",
    this.status = StatusUtil.none,
    this.message,
    this.isVisible = false,
    this.isChecked = false,
    this.imgUrl,
    this.signupRequestModel,
    this.imgUploadStatus = StatusUtil.none,
  });
  SignupState copyWith({
    int? selectedIndex,
    int? page,
    String? userType,
    StatusUtil? status,
    StatusUtil? imgUploadStatus,
    String? message,
    bool? isVisible,
    bool? isChecked,
    String? imgUrl,
    SignupRequestModel? signupRequestModel,
  }) {
    return SignupState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
      page: page ?? this.page,
      userType: userType ?? this.userType,
      status: status ?? this.status,
      message: message ?? this.message,
      isVisible: isVisible ?? this.isVisible,
      isChecked: isChecked ?? this.isChecked,
      imgUrl: imgUrl ?? this.imgUrl,
      signupRequestModel: signupRequestModel ?? this.signupRequestModel,
      imgUploadStatus: imgUploadStatus ?? this.imgUploadStatus,
    );
  }

  @override
  List<Object?> get props => [
    selectedIndex,
    page,
    userType,
    status,
    message,
    isVisible,
    isChecked,
    imgUrl,
    signupRequestModel,
    imgUploadStatus,
  ];
}
