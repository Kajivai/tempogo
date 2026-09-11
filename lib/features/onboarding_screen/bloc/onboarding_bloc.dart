import 'package:bloc/bloc.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/features/onboarding_screen/bloc/onboarding_event.dart';
import 'package:tempogo/features/onboarding_screen/bloc/onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(OnboardingState()) {
    on<OnboardingButtonEvent>(_updateNo);
    on<SkipButtonEvent>(_skip);
  }
  void _updateNo(
    OnboardingButtonEvent event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(state.copyWith(onboardNo: state.onboardNo! + 1));
    if (state.onboardNo! > 2) {
      await LocalStorage.saveBool(LocalStorage.onboard, true);
    }
  }

  void _skip(SkipButtonEvent event, Emitter<OnboardingState> emit) async {
    await LocalStorage.saveBool(LocalStorage.onboard, true);
  }
}
