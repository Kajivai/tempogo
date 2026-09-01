import 'package:bloc/bloc.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/features/onboarding_screen/bloc/onboarding_event.dart';
import 'package:tempogo/features/onboarding_screen/bloc/onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(OnboardingState()) {
    on<OnboardingButtonEvent>(_updateNo);
  }
  void _updateNo(OnboardingButtonEvent event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(onboardNo: state.onboardNo! + 1));
    if (state.onboardNo! > 2) {
      LocalStorage.saveBool(LocalStorage.onboard, true);
    }
  }
}
