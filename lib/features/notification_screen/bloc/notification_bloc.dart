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
      // Clone current visibility list
      final updatedVisibility = List<bool>.from(state.isVisible ?? []);

      // Ensure visibility list matches rideRequestList length
      if (updatedVisibility.length < state.rideRequestList.length) {
        updatedVisibility.addAll(
          List<bool>.filled(
            state.rideRequestList.length - updatedVisibility.length,
            false,
          ),
        );
      }

      // Flip the value at the selected index
      final index = event.selectedIndex!;
      updatedVisibility[index] = !updatedVisibility[index];

      emit(state.copyWith(isVisible: updatedVisibility, selectedIndex: index));
    });

    on<NewRideRequestEvent>((event, emit) {
      final updatedList = List<NotificationModel>.from(state.rideRequestList);

      // Insert new ride request at the top
      updatedList.insert(0, NotificationModel.fromJson(event.data));

      final initials = getPassengerInitials(updatedList);

      // Expand visibility list with a default false at the same index
      final updatedVisibility = List<bool>.from(state.isVisible ?? []);
      updatedVisibility.insert(0, false);

      emit(
        state.copyWith(
          rideRequestList: updatedList,
          passengerInitialsList: initials,
          isVisible: updatedVisibility,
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
