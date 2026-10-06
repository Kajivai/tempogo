import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tempogo/features/home_screen/model/route_request_model.dart';

class HomeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class RoutingEvent extends HomeEvent {
  final String? address;
  RoutingEvent({required this.address});
  @override
  List<Object?> get props => [address];
}

class ToggleVisibilityEvent extends HomeEvent {}

class GenerateRouteEvent extends HomeEvent {
  final RouteRequestModel? point;
  GenerateRouteEvent({required this.point});
  @override
  List<Object?> get props => [point];
}

class LiveLocationEvent extends HomeEvent {
  final bool isActive;
  LiveLocationEvent({required this.isActive});
  @override
  List<Object?> get props => [isActive];
}

class UserActiveStatusEvent extends HomeEvent {}

class UpdatePositionEvent extends HomeEvent {
  final Position position;

  UpdatePositionEvent(this.position);
  @override
  List<Object?> get props => [position];
}

class RequestRide extends HomeEvent {
  final RouteRequestModel? routeRequestModel;
  RequestRide({this.routeRequestModel});
  @override
  List<Object?> get props => [routeRequestModel];
}

class CenterPositionEvent extends HomeEvent {
  final bool? isCentered;
  CenterPositionEvent(this.isCentered);
  @override
  List<Object?> get props => [isCentered];
}

class ClearSearchResult extends HomeEvent {}

class CancelRideRequest extends HomeEvent {
  String? reqId;
  CancelRideRequest(this.reqId);
  @override
  List<Object?> get props => [reqId];
}

/// A ride lifecycle event from the server (RIDE_ACCEPTED, RIDE_ACCEPTED_LOCAL,
/// RIDE_REJECTED_BY_RIDER, RIDE_CANDIDATE_TIMED_OUT, RIDE_NO_RIDERS_FOUND,
/// RIDE_COMPLETED). Comes from the websocket, FCM, or NotificationBloc.
class RideEventReceived extends HomeEvent {
  final Map<String, dynamic> data;
  RideEventReceived(this.data);
  @override
  List<Object?> get props => [data];
}

/// Live location of the other person on the accepted ride.
class PeerLocationEvent extends HomeEvent {
  final double lat, lng;
  PeerLocationEvent({required this.lat, required this.lng});
  @override
  List<Object?> get props => [lat, lng];
}

/// Fired on app startup to restore a persisted active ride (accepted or
/// in-progress) from SharedPreferences so the route polyline reappears.
class RestoreActiveRideEvent extends HomeEvent {}
