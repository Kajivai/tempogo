import 'package:equatable/equatable.dart';

class NotificationEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class NewRideRequestEvent extends NotificationEvent {
  final Map<String, dynamic> data;
  NewRideRequestEvent(this.data);
  @override
  List<Object?> get props => [data];
}

class RideRequestExpiredEvent extends NotificationEvent {
  final String requestId;
  RideRequestExpiredEvent(this.requestId);
  @override
  List<Object?> get props => [requestId];
}

/// Removes a card locally WITHOUT calling reject_ride.php — used when the
/// server tells us the offer is gone (RIDE_CANCELLED push).
class RideRequestRemovedEvent extends NotificationEvent {
  final String requestId;
  RideRequestRemovedEvent(this.requestId);
  @override
  List<Object?> get props => [requestId];
}

class AcceptRideRequestEvent extends NotificationEvent {
  final String requestId;
  AcceptRideRequestEvent(this.requestId);
  @override
  List<Object?> get props => [requestId];
}

class ToggleInfoVisibility extends NotificationEvent {
  final int? selectedIndex;
  ToggleInfoVisibility({this.selectedIndex});
  @override
  List<Object?> get props => [selectedIndex];
}
