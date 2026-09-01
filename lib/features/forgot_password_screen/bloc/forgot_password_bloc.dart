import 'package:bloc/bloc.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/forgot_password_screen/bloc/forgot_password_event.dart';
import 'package:tempogo/features/forgot_password_screen/bloc/forgot_password_state.dart';
import 'package:tempogo/features/forgot_password_screen/service/forgot_password_service.dart';

class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  final ForgotPasswordService forgotPasswordService;
  ForgotPasswordBloc(this.forgotPasswordService)
    : super(ForgotPasswordState()) {
    on<SendOTPEventButton>(_sendOTP);
    on<VerifyOTPEvent>(_verifyOTP);
    on<UpdatePasswordEventButton>(_updatePassword);
  }
  void _sendOTP(
    SendOTPEventButton event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    emit(state.copyWith(status: StatusUtil.loading));
    final ApiResponse response = await forgotPasswordService.sendOTP(
      event.email!,
    );
    if (response.success) {
      emit(
        state.copyWith(
          status: StatusUtil.success,
          message: response.message,
          otpCode: response.data,
          email: event.email,
          success: response.success,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: StatusUtil.error,
          message: response.message,
          success: response.success,
        ),
      );
    }
  }

  void _verifyOTP(
    VerifyOTPEvent event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    int? userTypedOTP;
    emit(state.copyWith(status: StatusUtil.loading));
    if (event.otp!.length == 6 && int.tryParse(event.otp!) != null) {
      userTypedOTP = int.parse(event.otp!);
      if (userTypedOTP == state.otpCode) {
        emit(
          state.copyWith(
            status: StatusUtil.success,
            message: "OTP Verified.",
            success: true,
            resetPassword: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: StatusUtil.error,
            message: "OTP donot match.",
            success: false,
          ),
        );
      }
    }
  }

  void _updatePassword(
    UpdatePasswordEventButton event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    emit(state.copyWith(status: StatusUtil.loading));
    String? password;
    if (event.newPassword == event.confirmPassword) {
      password = event.newPassword;
      final ApiResponse response = await forgotPasswordService.updatePassoword(
        password!,
      );
      if (response.success) {
        emit(
          state.copyWith(
            status: StatusUtil.success,
            success: response.success,
            message: response.message,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: StatusUtil.error,
            success: response.success,
            message: response.message,
          ),
        );
      }
    } else {
      emit(
        state.copyWith(
          status: StatusUtil.error,
          message: "Password donot match.",
        ),
      );
    }
  }
}
