import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tempogo/core/network/websocket.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/api_status.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/home_screen/bloc/home_event.dart';
import 'package:tempogo/features/home_screen/bloc/home_state.dart';
import 'package:tempogo/features/home_screen/service/home_service.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeService homeService;
  final Websocket ws;
  HomeBloc(this.homeService, this.ws) : super(HomeState()) {
    on<RoutingEvent>(_getNames);
    on<GenerateRouteEvent>(_getCoordinates);
    on<LiveLocationEvent>(_getLiveLocation);
    on<PassengerActiveStatusEvent>(_setActive);
    on<UpdatePositionEvent>((event, emit) {
      emit(state.copyWith(currentPosition: event.position));
    });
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

    if (isAllowedRole && state.isActive == true) {
      // ✅ connect only once
      if (!ws.isConnected) {
        ws.connect(token);
      }

      // 🛑 Cancel previous stream
      await state.positionStream?.cancel();

      final subscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen((position) {
            ws.sendLocation(position.latitude, position.longitude);

            // ✅ use event instead of emit
            add(UpdatePositionEvent(position));
          });

      emit(
        state.copyWith(positionStream: subscription, isActive: event.isActive),
      );
    } else {
      // 🔴 STOP tracking
      await state.positionStream?.cancel();
      ws.disconnect();
      emit(state.copyWith(positionStream: null, isActive: event.isActive));
    }
  }

  void _setActive(
    PassengerActiveStatusEvent event,
    Emitter<HomeState> emit,
  ) async {
    String role = await LocalStorage.getString(LocalStorage.role);

    if (role == "PASSENGER" || role == "RIDER") {
      final newStatus = !(state.isActive ?? false);

      emit(state.copyWith(isActive: newStatus));
      ws.channel?.sink.add(
        jsonEncode({
          "type": "SET_STATUS",
          "status": newStatus ? "ACTIVE" : "OFFLINE",
        }),
      );
      add(LiveLocationEvent(isActive: newStatus));
    }
  }
}
