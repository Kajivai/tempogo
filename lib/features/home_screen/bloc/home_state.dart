import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:tempogo/core/network/websocket.dart';
import 'package:tempogo/core/utils/ride_status.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/home_screen/model/get_passenger_model.dart';
import 'package:tempogo/features/home_screen/model/get_rider_model.dart';
import 'package:tempogo/features/home_screen/model/location_search_model.dart';
import 'package:tempogo/features/home_screen/model/ride_request_response_model.dart';
import 'package:tempogo/features/home_screen/model/route_respond_model.dart';

class HomeState extends Equatable {
  final StatusUtil? status, searchStatus;
  final RideStatus? rideRequestStatus;
  final String? message;
  final List<LocationSearchModel>? searchResult;
  final RouteRespondModel? routeRespondModel;
  final Position? currentPosition;
  final StreamSubscription<Position>? positionStream;
  final bool? isActive, visible, isCentered;
  final List<GetRiderModel>? nearbyRiders;
  final List<GetPassengerModel>? nearbyPassengers;
  final AlignOnUpdate? alignPositionOnUpdate;
  final RideRequestResponseModel? requestResponseModel;

  // 🆕 Accepted-ride tracking
  /// Live location of the OTHER person on the ride (rider for a passenger,
  /// passenger for a rider). Starts at the accept payload's position and is
  /// then updated by PEER_LOCATION_UPDATE.
  final LatLng? peerLocation;

  /// e.g. "Ram Bahadur • BA 1 PA 2345" — shown to the passenger.
  final String? peerLabel;

  /// Request id of the ride currently reserved/accepted on this device.
  final String? activeRequestId;

  /// One-shot message for ride events (declined, no riders, completed...).
  /// Separate from `message` so unrelated handlers don't trigger snackbars.
  final String? rideEventMessage;

  final List<LatLng>? activePolyline;
  final LatLng? animatedPeerLocation;

  const HomeState({
    this.status = StatusUtil.none,
    this.message,
    this.searchResult,
    this.searchStatus = StatusUtil.none,
    this.routeRespondModel,
    this.positionStream,
    this.currentPosition,
    this.isActive = false,
    this.nearbyPassengers,
    this.nearbyRiders,
    this.visible = false,
    this.alignPositionOnUpdate = AlignOnUpdate.never,
    this.isCentered = false,
    this.rideRequestStatus = RideStatus.none,
    this.requestResponseModel,
    this.peerLocation,
    this.peerLabel,
    this.activeRequestId,
    this.rideEventMessage,
    this.activePolyline,
    this.animatedPeerLocation,
  });

  /// [clearActiveRide] resets the route, peer marker and active request id
  /// (needed because `x ?? this.x` can't set a field back to null).
  HomeState copyWith({
    StatusUtil? status,
    StatusUtil? searchStatus,
    String? message,
    List<LocationSearchModel>? searchResult,
    RouteRespondModel? routeRespondModel,
    Position? currentPosition,
    StreamSubscription<Position>? positionStream,
    bool? isActive,
    List<GetRiderModel>? nearbyRiders,
    List<GetPassengerModel>? nearbyPassengers,
    bool? visible,
    AlignOnUpdate? alignPositionOnUpdate,
    bool? isCentered,
    RideStatus? rideRequestStatus,
    RideRequestResponseModel? requestResponseModel,
    LatLng? peerLocation,
    String? peerLabel,
    String? activeRequestId,
    String? rideEventMessage,
    bool clearActiveRide = false,
    List<LatLng>? activePolyline,
    LatLng? animatedPeerLocation,
  }) {
    return HomeState(
      status: status ?? this.status,
      message: message ?? this.message,
      searchResult: searchResult ?? this.searchResult,
      searchStatus: searchStatus ?? this.searchStatus,
      routeRespondModel: clearActiveRide
          ? null
          : (routeRespondModel ?? this.routeRespondModel),
      positionStream: positionStream ?? this.positionStream,
      currentPosition: currentPosition ?? this.currentPosition,
      isActive: isActive ?? this.isActive,
      nearbyPassengers: nearbyPassengers ?? this.nearbyPassengers,
      nearbyRiders: nearbyRiders ?? this.nearbyRiders,
      visible: visible ?? this.visible,
      alignPositionOnUpdate:
          alignPositionOnUpdate ?? this.alignPositionOnUpdate,
      isCentered: isCentered ?? this.isCentered,
      rideRequestStatus: rideRequestStatus ?? this.rideRequestStatus,
      requestResponseModel: requestResponseModel ?? this.requestResponseModel,
      peerLocation: clearActiveRide
          ? null
          : (peerLocation ?? this.peerLocation),
      peerLabel: clearActiveRide ? null : (peerLabel ?? this.peerLabel),
      activeRequestId: clearActiveRide
          ? null
          : (activeRequestId ?? this.activeRequestId),
      rideEventMessage: rideEventMessage ?? this.rideEventMessage,
      activePolyline: activePolyline ?? this.activePolyline,
      animatedPeerLocation: animatedPeerLocation ?? this.animatedPeerLocation,
    );
  }

  @override
  List<Object?> get props => [
    status,
    message,
    searchResult,
    searchStatus,
    routeRespondModel,
    currentPosition,
    positionStream,
    isActive,
    nearbyPassengers,
    nearbyRiders,
    visible,
    alignPositionOnUpdate,
    isCentered,
    rideRequestStatus,
    requestResponseModel,
    peerLocation,
    peerLabel,
    activeRequestId,
    rideEventMessage,
    activePolyline,
    animatedPeerLocation,
  ];
}
