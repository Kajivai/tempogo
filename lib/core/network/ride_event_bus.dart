import 'dart:async';

/// App-wide bus for ride lifecycle events that arrive outside HomeBloc:
///  - FCM pushes (RIDE_ACCEPTED, RIDE_REJECTED_BY_RIDER, ...) from NetworkService
///  - the rider's own accept result (RIDE_ACCEPTED_LOCAL) from NotificationBloc
/// HomeBloc is the only subscriber; it turns each event into map/route state.
class RideEventBus {
  final _controller = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get stream => _controller.stream;

  void emit(Map<String, dynamic> event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  void dispose() => _controller.close();
}
