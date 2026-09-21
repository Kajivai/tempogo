import 'package:equatable/equatable.dart';
import 'package:tempogo/features/notification_screen/model/notification_model.dart';

class NotificationState extends Equatable {
  final List<NotificationModel> rideRequestList;
  final List<String> passengerInitialsList;
  final bool? isVisible;
  final int? selectedIndex;

  const NotificationState({
    this.rideRequestList = const [],
    this.passengerInitialsList = const [],
    this.isVisible = false,
    this.selectedIndex,
  });

  NotificationState copyWith({
    List<NotificationModel>? rideRequestList,
    List<String>? passengerInitialsList,
    bool? isVisible,
    int? selectedIndex,
  }) {
    return NotificationState(
      rideRequestList: rideRequestList ?? this.rideRequestList,
      passengerInitialsList:
          passengerInitialsList ?? this.passengerInitialsList,
      isVisible: isVisible ?? this.isVisible,
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }

  @override
  List<Object?> get props => [
    rideRequestList,
    passengerInitialsList,
    isVisible,
    selectedIndex,
  ];
}
