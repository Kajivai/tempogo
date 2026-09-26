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
