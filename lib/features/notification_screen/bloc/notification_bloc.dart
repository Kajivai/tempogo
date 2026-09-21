import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/features/home_screen/bloc/home_state.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_event.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_state.dart';
import 'package:tempogo/features/notification_screen/model/notification_model.dart';
import 'package:tempogo/features/notification_screen/service/notification_service.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationService notificationService;
  NotificationBloc(this.notificationService) : super(NotificationState()) {
    on<ToggleInfoVisibility>((event, emit) {
      if (state.isVisible == false) {
        emit(
          state.copyWith(isVisible: true, selectedIndex: event.selectedIndex),
        );
      } else {
        emit(state.copyWith(isVisible: false));
      }
    });
    on<NewRideRequestEvent>((event, emit) {
      final updatedList = List<NotificationModel>.from(state.rideRequestList);

      updatedList.insert(0, NotificationModel.fromJson(event.data));

      final initials = getPassengerInitials(updatedList);

      emit(
        state.copyWith(
          rideRequestList: updatedList,
          passengerInitialsList: initials,
        ),
      );
    });

    on<RideRequestExpiredEvent>((event, emit) async {
      await notificationService.rejectRideRequest(event.requestId);
      final exists = state.rideRequestList.any(
        (item) => item.requestId == event.requestId,
      );

      if (!exists) return;
      final updatedList = state.rideRequestList
          .where((item) => item.requestId != event.requestId)
          .toList();

      emit(
        state.copyWith(
          rideRequestList: updatedList,
          passengerInitialsList: getPassengerInitials(updatedList),
        ),
      );
    });
    on<AcceptRideRequestEvent>((event, emit) async {
      await notificationService.acceptRideRequest(event.requestId);
      final exists = state.rideRequestList.any(
        (item) => item.requestId == event.requestId,
      );

      if (!exists) return;
      final updatedList = state.rideRequestList
          .where((item) => item.requestId != event.requestId)
          .toList();

      emit(
        state.copyWith(
          rideRequestList: updatedList,
          passengerInitialsList: getPassengerInitials(updatedList),
        ),
      );
    });
  }

  List<String> getPassengerInitials(List<NotificationModel> updatedList) {
    return updatedList.map((item) {
      final name = item.passengerName?.trim();
      if (name == null || name.isEmpty) return '?';

      final parts = name.split(RegExp(r'\s+'));
      final initials = parts
          .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
          .join();

      return initials.isEmpty ? '?' : initials;
    }).toList();
  }
}
