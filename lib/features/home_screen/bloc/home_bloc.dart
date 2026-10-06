import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:tempogo/core/network/ride_event_bus.dart';
import 'package:tempogo/core/utils/injection_container.dart';
import 'package:tempogo/features/home_screen/model/route_respond_model.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_bloc.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_event.dart';
import 'package:tempogo/core/network/websocket.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/api_status.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/core/utils/ride_status.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/home_screen/bloc/home_event.dart';
import 'package:tempogo/features/home_screen/bloc/home_state.dart';
import 'package:tempogo/features/home_screen/model/route_request_model.dart';
import 'package:tempogo/features/home_screen/service/home_service.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeService homeService;
  final Websocket ws;
  final RideEventBus rideEventBus;

  StreamSubscription? _ridersSub;
  StreamSubscription? _passengersSub;
  StreamSubscription? _wsRideEventsSub;
  StreamSubscription? _busSub;
  StreamSubscription? _wsRideRequestSub;
  StreamSubscription? _peerSub;

  HomeBloc(this.homeService, this.ws, this.rideEventBus) : super(HomeState()) {
    on<RoutingEvent>(_getNames);
    on<GenerateRouteEvent>(_getCoordinates);
    on<LiveLocationEvent>(_getLiveLocation);
    on<UserActiveStatusEvent>(_setActive);
    on<ToggleVisibilityEvent>(_toggleVisibility);
    on<CenterPositionEvent>(_centerPostion);
    on<RequestRide>(_requestRide);
    on<RideEventReceived>(_onRideEvent);
    on<PeerLocationEvent>((event, emit) async {
      final newPoint = LatLng(event.lat, event.lng);

      final oldPoint = state.animatedPeerLocation ?? state.peerLocation;

      // 1?? update raw position immediately
      emit(state.copyWith(peerLocation: newPoint));

      // 2?? smooth animation (no jump)
      if (oldPoint != null) {
        const steps = 10;
        const duration = Duration(milliseconds: 500);

        for (int i = 1; i <= steps; i++) {
          final lat =
              oldPoint.latitude +
              (newPoint.latitude - oldPoint.latitude) * (i / steps);

          final lng =
              oldPoint.longitude +
              (newPoint.longitude - oldPoint.longitude) * (i / steps);

          await Future.delayed(duration ~/ steps);

          emit(state.copyWith(animatedPeerLocation: LatLng(lat, lng)));
        }
      } else {
        emit(state.copyWith(animatedPeerLocation: newPoint));
      }

      // 3?? route trimming (your snippet goes HERE ??)
      if (state.activePolyline != null && state.activePolyline!.isNotEmpty) {
        final points = List<LatLng>.from(state.activePolyline!);

        int closestIndex = 0;
        double minDist = double.infinity;

        for (int i = 0; i < points.length; i++) {
          final dist = const Distance().as(
            LengthUnit.Meter,
            newPoint,
            points[i],
          );

          if (dist < minDist) {
            minDist = dist;
            closestIndex = i;
          }
        }

        // only trim when close enough (prevents jump cutting)
        if (minDist < 50) {
          final remaining = points.sublist(closestIndex);
          emit(state.copyWith(activePolyline: remaining));
        }
      }
    });
    on<ClearSearchResult>((event, emit) {
      emit(state.copyWith(searchResult: []));
    });
    on<UpdatePositionEvent>((event, emit) {
      final newPos = LatLng(event.position.latitude, event.position.longitude);

      emit(state.copyWith(currentPosition: event.position));

      final poly = state.activePolyline;
      if (poly == null || poly.isEmpty) return;

      int closestIndex = 0;
      double minDist = double.infinity;

      for (int i = 0; i < poly.length; i++) {
        final dist = const Distance().as(LengthUnit.Meter, newPos, poly[i]);

        if (dist < minDist) {
          minDist = dist;
          closestIndex = i;
        }
      }

      // ?? IMPORTANT: only update if near route
      if (minDist < 50) {
        final remaining = poly.sublist(closestIndex);

        emit(state.copyWith(activePolyline: remaining));
      }
    });
    _ridersSub = ws.ridersStream.listen((riders) {
      emit(state.copyWith(nearbyRiders: riders));
    });

    _passengersSub = ws.passengersStream.listen((passengers) {
      emit(state.copyWith(nearbyPassengers: passengers));
    });

    // 🆕 Ride lifecycle events: from the socket, and from FCM /
    // NotificationBloc via the bus. Both funnel into the same handler,
    // which ignores duplicates (the same event can arrive on both).
    _wsRideEventsSub = ws.rideEventsStream.listen(
      (data) => add(RideEventReceived(data)),
    );
    _busSub = rideEventBus.stream.listen(
      (data) => add(RideEventReceived(data)),
    );
    _peerSub = ws.peerLocationStream.listen(
      (p) => add(PeerLocationEvent(lat: p.lat, lng: p.lng)),
    );

    // ? Real-time RIDE_REQUEST via WebSocket relay ? NotificationBloc.
    // The server sends the full ride payload when a rider is dispatched.
    // This fires NewRideRequestEvent so the notification card appears
    // immediately � FCM is only a fallback when the socket is not connected.
    _wsRideRequestSub = ws.rideRequestStream.listen((data) {
      getIt<NotificationBloc>().add(NewRideRequestEvent(data));
    });

    on<RestoreActiveRideEvent>(_restoreActiveRide);
    on<CancelRideRequest>((event, emit) async {
      final response = await homeService.cancelRide(event.reqId!);
      if (response.success) {
        emit(
          state.copyWith(
            rideRequestStatus: RideStatus.cancelled,
            message: response.message,
            clearActiveRide: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            rideRequestStatus: RideStatus.error,
            message: response.message,
          ),
        );
      }
    });
  }

  @override
  Future<void> close() {
    _ridersSub?.cancel();
    _passengersSub?.cancel();
    _wsRideEventsSub?.cancel();
    _busSub?.cancel();
    _peerSub?.cancel();
    _wsRideRequestSub?.cancel();
    return super.close();
  }

  /* =========================
     🚖 RIDE LIFECYCLE EVENTS
  ========================= */
  Future<void> _onRideEvent(
    RideEventReceived event,
    Emitter<HomeState> emit,
  ) async {
    final data = event.data;
    final type = data['type']?.toString();
    final requestId = data['request_id']?.toString();
    final role = await LocalStorage.getString(LocalStorage.role);

    switch (type) {
      // PASSENGER: server says a rider accepted (socket or FCM payload).
      // RIDER: RIDE_ACCEPTED_LOCAL, published by NotificationBloc after
      // accept_ride.php succeeded. Both carry pickup + destination.
      case 'RIDE_ACCEPTED':
      case 'RIDE_ACCEPTED_LOCAL':
        if (requestId == null) return;

        // Same event can arrive via socket AND FCM — handle it once.
        if (state.rideRequestStatus == RideStatus.accepted &&
            state.activeRequestId == requestId) {
          return;
        }
        // Passenger: ignore an accept for a request that isn't ours.
        if (role == 'PASSENGER' &&
            state.activeRequestId != null &&
            state.activeRequestId != requestId) {
          return;
        }

        final pickup = _pointFrom(data, 'pickup');
        final destination = _pointFrom(data, 'destination');

        // Rider's point: the rider's own GPS on the rider device; the
        // location sent in the accept notification on the passenger device.
        Rider? rider;
        if (role == 'RIDER') {
          final pos = state.currentPosition ?? await _tryGetPosition();
          if (pos != null) {
            rider = Rider(lat: pos.latitude, lng: pos.longitude);
          }
        } else {
          rider = _pointFrom(data, 'rider');
        }

        final riderMap = data['rider'] is Map ? data['rider'] as Map : const {};
        final name = (riderMap['name'] ?? data['rider_name'])?.toString();
        final plate = (riderMap['vehicle_plate_number'] ?? data['rider_plate'])
            ?.toString();
        final label = [
          name,
          plate,
        ].where((e) => e != null && e.isNotEmpty).join(' • ');

        // Initial marker for the OTHER person until live updates arrive.
        final peer = role == 'RIDER' ? pickup : rider;

        emit(
          state.copyWith(
            rideRequestStatus: RideStatus.accepted,
            activeRequestId: requestId,
            peerLocation: (peer?.lat != null && peer?.lng != null)
                ? LatLng(peer!.lat!, peer.lng!)
                : null,
            peerLabel: role == 'PASSENGER' && label.isNotEmpty ? label : null,
            rideEventMessage: role == 'PASSENGER'
                ? 'Ride accepted! Your driver is on the way.'
                : null,
          ),
        );

        // Route: rider -> pickup -> destination (route.php with a rider
        // returns both legs, drawn in two colors by HomePage).
        if (rider != null && pickup != null && destination != null) {
          add(
            GenerateRouteEvent(
              point: RouteRequestModel(
                rider: rider,
                pickup: pickup,
                destination: destination,
              ),
            ),
          );
        }
        break;

      case 'RIDE_REJECTED_BY_RIDER':
      case 'RIDE_CANDIDATE_TIMED_OUT':
        if (role != 'PASSENGER') return;
        final riderMap = data['rider'] is Map ? data['rider'] as Map : const {};
        final who = riderMap['name']?.toString() ?? 'A driver';
        emit(
          state.copyWith(
            rideEventMessage: type == 'RIDE_CANDIDATE_TIMED_OUT'
                ? "$who didn't respond. Finding another driver…"
                : '$who declined your request. Finding another driver…',
          ),
        );
        break;

      case 'RIDE_NO_RIDERS_FOUND':
        if (role != 'PASSENGER') return;
        emit(
          state.copyWith(
            rideRequestStatus: RideStatus.error,
            rideEventMessage: 'No riders found nearby. Please try again.',
            clearActiveRide: true,
          ),
        );
        break;

      case 'RIDE_COMPLETED':
        if (requestId != null &&
            state.activeRequestId != null &&
            state.activeRequestId != requestId) {
          return;
        }
        emit(
          state.copyWith(
            rideRequestStatus: RideStatus.completed,
            rideEventMessage: "You've arrived. Ride completed.",
            clearActiveRide: true,
          ),
        );
        break;
    }
  }

  void _requestRide(RequestRide event, Emitter<HomeState> emit) async {
    emit(state.copyWith(rideRequestStatus: RideStatus.pending));
    if (!(state.isActive ?? false)) {
      add(LiveLocationEvent(isActive: true));
    }

    final response = await homeService.requestRide(event.routeRequestModel!);
    if (response.success) {
      emit(
        state.copyWith(
          rideRequestStatus: RideStatus.pending,
          message: response.message,
          requestResponseModel: response.data,
          activeRequestId: response.data?.requestId,
        ),
      );
    } else {
      emit(
        state.copyWith(
          rideRequestStatus: RideStatus.error,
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
          alignPositionOnUpdate: AlignOnUpdate.once,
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

    if (!response.success || response.data?.legs == null) {
      emit(state.copyWith(status: StatusUtil.error, message: response.message));
      return;
    }

    final legs = response.data!.legs;

    final List<LatLng> points = [];

    // -----------------------------
    // SAFE POLYLINE PARSING
    // -----------------------------
    void addPolyline(List? poly) {
      if (poly == null || poly.isEmpty) return;

      for (final c in poly) {
        if (c == null || c.length < 2) continue;

        final lng = double.tryParse(c[0].toString());
        final lat = double.tryParse(c[1].toString());

        if (lat == null || lng == null) continue;

        points.add(LatLng(lat, lng));
      }
    }

    addPolyline(legs.riderToPickup?.polyline);
    addPolyline(legs.pickupToDestination?.polyline);

    if (points.isEmpty) {
      emit(state.copyWith(status: StatusUtil.error, message: "Route is empty"));
      return;
    }

    emit(
      state.copyWith(
        status: StatusUtil.success,
        message: response.message,
        routeRespondModel: response.data,
        activePolyline: points,
      ),
    );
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

  Future<Position?> _tryGetPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _restoreActiveRide(
    RestoreActiveRideEvent event,
    Emitter<HomeState> emit,
  ) async {
    final saved = await LocalStorage.getActiveRide();
    if (saved == null) return;

    final requestId = saved['request_id'];
    final routeJson = saved['route_json'];

    if (requestId == null || requestId.isEmpty) return;

    RouteRespondModel? route;
    if (routeJson != null && routeJson.isNotEmpty) {
      try {
        route = RouteRespondModel.fromJson(
          Map<String, dynamic>.from(jsonDecode(routeJson) as Map),
        );
      } catch (_) {}
    }

    emit(
      state.copyWith(
        rideRequestStatus: RideStatus.accepted,
        activeRequestId: requestId,
        routeRespondModel: route,
      ),
    );
  }
}

/// Reads a lat/lng point from either shape the server uses:
///  - nested:  data['pickup'] = {'lat': .., 'lng': ..}   (socket / HTTP)
///  - flat:    data['pickup_lat'], data['pickup_lng']     (FCM, all strings)

/// Called once on startup: reads persisted active-ride data from
/// SharedPreferences and re-emits the accepted state + route so the
/// polyline reappears even after the app was killed.

Rider? _pointFrom(Map data, String key) {
  final nested = data[key];
  final latRaw = nested is Map ? nested['lat'] : data['${key}_lat'];
  final lngRaw = nested is Map ? nested['lng'] : data['${key}_lng'];
  final lat = double.tryParse('${latRaw ?? ''}');
  final lng = double.tryParse('${lngRaw ?? ''}');
  if (lat == null || lng == null) return null;
  return Rider(lat: lat, lng: lng);
}
