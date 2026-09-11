class RouteRequestModel {
  Start? start;
  End? end;

  RouteRequestModel({this.start, this.end});

  RouteRequestModel.fromJson(Map<String, dynamic> json) {
    start = json['start'] != null ? new Start.fromJson(json['start']) : null;
    end = json['end'] != null ? new End.fromJson(json['end']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.start != null) {
      data['start'] = this.start!.toJson();
    }
    if (this.end != null) {
      data['end'] = this.end!.toJson();
    }
    return data;
  }
}

class Start {
  double? lat;
  double? lng;

  Start({this.lat, this.lng});

  Start.fromJson(Map<String, dynamic> json) {
    lat = json['lat'];
    lng = json['lng'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['lat'] = this.lat;
    data['lng'] = this.lng;
    return data;
  }
}

class End {
  double? lat;
  double? lng;

  End({this.lat, this.lng});

  End.fromJson(Map<String, dynamic> json) {
    lat = json['lat'];
    lng = json['lng'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['lat'] = this.lat;
    data['lng'] = this.lng;
    return data;
  }
}
