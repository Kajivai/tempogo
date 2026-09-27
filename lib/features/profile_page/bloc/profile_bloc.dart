import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/core/network/network_service.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/features/profile_page/bloc/profile_event.dart';
import 'package:tempogo/features/profile_page/bloc/profile_state.dart';
import 'package:tempogo/features/profile_page/model/logout_model.dart';
import 'package:tempogo/features/profile_page/service/profile_service.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileService profileService;
  ProfileBloc(this.profileService) : super(ProfileState()) {
    on<LogoutEvent>((event, emit) async {
      LogoutModel info = LogoutModel(fcmToken: NetworkService.fcmToken);
      final response = await profileService.logout(info);
      if (response.success) {
        LocalStorage.removeKey(LocalStorage.role);
        LocalStorage.removeKey(LocalStorage.token);
        LocalStorage.saveBool(LocalStorage.isLoggedIn, false);
        emit(state.copyWith(success: response.success, msg: response.message));
      } else {
        emit(state.copyWith(success: response.success, msg: response.message));
      }
    });
  }
}
