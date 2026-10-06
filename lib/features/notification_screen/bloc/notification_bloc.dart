import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/core/network/ride_event_bus.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_event.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_state.dart';
import 'package:tempogo/features/notification_screen/model/notification_model.dart';
import 'package:tempogo/features/notification_screen/service/notification_service.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationService notificationService;
  final RideEventBus rideEventBus;

  NotificationBloc(this.notificationService, this.rideEventBus)
    : super(NotificationState()) {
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

      final newItem = NotificationModel.fromJson(event.data);

      final exists = updatedList.any(
        (item) => item.requestId == newItem.requestId,
      );

      if (exists) return; // 🚫 prevent duplicate

      updatedList.insert(0, newItem);

      final initials = getPassengerInitials(updatedList);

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

    on<RideRequestRemovedEvent>((event, emit) {
      final index = state.rideRequestList.indexWhere(
        (item) => item.requestId == event.requestId,
      );
      if (index == -1) return;

      final updatedList = List<NotificationModel>.from(state.rideRequestList)
        ..removeAt(index);

      // Keep the per-card visibility flags aligned with the list.
      final updatedVisibility = List<bool>.from(state.isVisible ?? []);
      if (index < updatedVisibility.length) updatedVisibility.removeAt(index);

      emit(
        state.copyWith(
          rideRequestList: updatedList,
          passengerInitialsList: getPassengerInitials(updatedList),
          isVisible: updatedVisibility,
        ),
      );
    });

    on<AcceptRideRequestEvent>((event, emit) async {
      final response = await notificationService.acceptRideRequest(
        event.requestId,
      );

      // Hand the accepted ride (pickup/destination from accept_ride.php) to
      // HomeBloc so it can generate the rider -> pickup -> destination route.
      if (response.success && response.data is Map) {
        rideEventBus.emit({
          ...Map<String, dynamic>.from(response.data as Map),
          'type': 'RIDE_ACCEPTED_LOCAL',
          'request_id': event.requestId,
        });
      }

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
