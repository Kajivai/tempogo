import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tempogo/core/network/websocket.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/api_status.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/core/utils/ride_status.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/home_screen/bloc/home_event.dart';
import 'package:tempogo/features/home_screen/bloc/home_state.dart';
import 'package:tempogo/features/home_screen/service/home_service.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeService homeService;
  final Websocket ws;

  StreamSubscription? _ridersSub;
  StreamSubscription? _passengersSub;

  HomeBloc(this.homeService, this.ws) : super(HomeState()) {
    on<RoutingEvent>(_getNames);
    on<GenerateRouteEvent>(_getCoordinates);
    on<LiveLocationEvent>(_getLiveLocation);
    on<UserActiveStatusEvent>(_setActive);
    on<ToggleVisibilityEvent>(_toggleVisibility);
    on<CenterPositionEvent>(_centerPostion);
    on<RequestRide>(_requestRide);
    on<ClearSearchResult>((event, emit) {
      emit(state.copyWith(searchResult: []));
    });
    on<UpdatePositionEvent>((event, emit) {
      emit(state.copyWith(currentPosition: event.position));
    });
    _ridersSub = ws.ridersStream.listen((riders) {
      emit(state.copyWith(nearbyRiders: riders));
    });

    _passengersSub = ws.passengersStream.listen((passengers) {
      emit(state.copyWith(nearbyPassengers: passengers));
    });
  }

  @override
  Future<void> close() {
    _ridersSub?.cancel();
    _passengersSub?.cancel();
    return super.close();
  }

  void _requestRide(RequestRide event, Emitter<HomeState> emit) async {
    emit(state.copyWith(rideRequestStatus: RideStatus.pending));
    final response = await homeService.requestRide(event.routeRequestModel!);
    if (response.success) {
      emit(
        state.copyWith(
          rideRequestStatus: RideStatus.success,
          message: response.message,
          requestResponseModel: response.data,
        ),
      );
    } else {
      emit(
        state.copyWith(
          rideRequestStatus: RideStatus.cancelled,
          message: response.message,
        ),
      );
    }
  }

  void _centerPostion(CenterPositionEvent event, Emitter<HomeState> emit) {
    if (event.isCentered == true) {
      emit(
        state.copyWith(
          isCentered: event.isCentered,
          alignPositionOnUpdate: AlignOnUpdate.always,
        ),
      );
    } else if (event.isCentered == false) {
      emit(
        state.copyWith(
          isCentered: event.isCentered,
          alignPositionOnUpdate: AlignOnUpdate.never,
        ),
      );
    }
  }

  void _toggleVisibility(ToggleVisibilityEvent event, Emitter<HomeState> emit) {
    if (!state.visible!) {
      emit(state.copyWith(visible: true));
    } else {
      emit(state.copyWith(visible: false));
    }
  }

  void _getNames(RoutingEvent event, Emitter<HomeState> emit) async {
    emit(state.copyWith(searchStatus: StatusUtil.loading));
    final ApiResponse response = await homeService.getPlaceName(event.address!);
    if (response.type == ApiStatus.success) {
      emit(
        state.copyWith(
          searchStatus: StatusUtil.success,
          message: response.message,
          searchResult: response.data,
        ),
      );
    } else {
      emit(
        state.copyWith(
          searchStatus: StatusUtil.error,
          message: response.message,
        ),
      );
    }
  }

  void _getCoordinates(
    GenerateRouteEvent event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: StatusUtil.loading));
    final ApiResponse response = await homeService.getCoordinates(event.point!);
    if (response.type == ApiStatus.success) {
      emit(
        state.copyWith(
          status: StatusUtil.success,
          message: response.message,
          routeRespondModel: response.data,
        ),
      );
    } else {
      emit(
        state.copyWith(
          searchStatus: StatusUtil.error,
          message: response.message,
        ),
      );
    }
  }

  void _getLiveLocation(
    LiveLocationEvent event,
    Emitter<HomeState> emit,
  ) async {
    String token = await LocalStorage.getString(LocalStorage.token);
    String role = await LocalStorage.getString(LocalStorage.role);

    final isAllowedRole = role == "RIDER" || role == "PASSENGER";

    if (isAllowedRole && event.isActive == true) {
      if (!ws.isConnected) {
        // 🔧 connect() now needs the role too, so incoming "SUCCESS"
        // nearby-list payloads can be parsed into the right typed list.
        ws.connect(token, role);
      }
      await state.positionStream?.cancel();
      Position initialPosition;
      try {
        initialPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
      } catch (e) {
        emit(state.copyWith(isActive: false));
        return;
      }
      ws.setActiveStatus(
        true,
        lat: initialPosition.latitude,
        lng: initialPosition.longitude,
      );

      add(UpdatePositionEvent(initialPosition));

      final subscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen((position) {
            ws.sendLocation(position.latitude, position.longitude);
            // 🔧 removed: ws.getNearbyUsers(role) — that call tried to add
            // a second listener to a single-subscription stream on every
            // GPS tick and would throw "Stream has already been listened
            // to." The backend already pushes an updated nearby list after
            // every LOCATION_UPDATE it processes; ridersStream/
            // passengersStream (subscribed to above, once) pick it up.

            // ✅ use event instead of emit
            add(UpdatePositionEvent(position));
          });

      emit(state.copyWith(positionStream: subscription, isActive: true));
    } else {
      // 🔴 STOP tracking
      await state.positionStream?.cancel();

      // ✅ tell the backend we're going offline before dropping the socket,
      // so other active users stop seeing us in nearby results right away.
      if (ws.isConnected) {
        ws.setActiveStatus(false);
      }
      ws.disconnect();

      emit(state.copyWith(positionStream: null, isActive: false));
    }
  }

  void _setActive(UserActiveStatusEvent event, Emitter<HomeState> emit) async {
    String role = await LocalStorage.getString(LocalStorage.role);
    if (role == "PASSENGER" || role == "RIDER") {
      final newStatus = !(state.isActive ?? false);
      add(LiveLocationEvent(isActive: newStatus));
      if (!newStatus) {
        emit(state.copyWith(nearbyPassengers: [], nearbyRiders: []));
      }
    }
  }
}
