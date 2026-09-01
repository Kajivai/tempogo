import 'package:equatable/equatable.dart';

class OnboardingState extends Equatable {
  final int? onboardNo;
  const OnboardingState({this.onboardNo = 0});
  OnboardingState copyWith({int? onboardNo}) {
    return OnboardingState(onboardNo: onboardNo ?? this.onboardNo);
  }

  @override
  List<Object?> get props => [onboardNo];
}
