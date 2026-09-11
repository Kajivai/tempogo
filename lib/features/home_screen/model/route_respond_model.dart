class RouteRespondModel {
  double? distance;
  double? duration;
  List<PolylinePoint>? polyline;

  RouteRespondModel({this.distance, this.duration, this.polyline});

  RouteRespondModel.fromJson(Map<String, dynamic> json) {
    distance = (json['distance'] as num?)?.toDouble();
    duration = (json['duration'] as num?)?.toDouble();
    if (json['polyline'] != null) {
      polyline = (json['polyline'] as List)
          .map((coords) => PolylinePoint.fromList(coords))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['distance'] = distance;
    data['duration'] = duration;
    if (polyline != null) {
      data['polyline'] = polyline!.map((v) => v.toList()).toList();
    }
    return data;
  }
}

class PolylinePoint {
  double lon;
  double lat;

  PolylinePoint({required this.lon, required this.lat});

  /// Construct from [lon, lat] array
  factory PolylinePoint.fromList(List<dynamic> coords) {
    return PolylinePoint(
      lon: (coords[0] as num).toDouble(),
      lat: (coords[1] as num).toDouble(),
    );
  }

  /// Convert back to [lon, lat] array
  List<double> toList() => [lon, lat];
}
