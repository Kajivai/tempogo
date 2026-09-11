import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tempogo/core/network/websocket.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/home_screen/model/location_search_model.dart';
import 'package:tempogo/features/home_screen/model/route_respond_model.dart';

class HomeState extends Equatable {
  final StatusUtil? status, searchStatus;
  final String? message;
  final List<LocationSearchModel>? searchResult;
  final RouteRespondModel? routeRespondModel;
  final Position? currentPosition;
  final StreamSubscription<Position>? positionStream;
  final bool? isActive;

  const HomeState({
    this.status = StatusUtil.none,
    this.message,
    this.searchResult,
    this.searchStatus = StatusUtil.none,
    this.routeRespondModel,
    this.positionStream,
    this.currentPosition,
    this.isActive = false,
  });
  HomeState copyWith({
    StatusUtil? status,
    StatusUtil? searchStatus,
    String? message,
    List<LocationSearchModel>? searchResult,
    RouteRespondModel? routeRespondModel,
    Position? currentPosition,
    StreamSubscription<Position>? positionStream,
    bool? isActive,
  }) {
    return HomeState(
      status: status ?? this.status,
      message: message ?? this.message,
      searchResult: searchResult ?? this.searchResult,
      searchStatus: searchStatus ?? this.searchStatus,
      routeRespondModel: routeRespondModel ?? this.routeRespondModel,
      positionStream: positionStream ?? this.positionStream,
      currentPosition: currentPosition ?? this.currentPosition,
      isActive: isActive ?? this.isActive,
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
  ];
}
