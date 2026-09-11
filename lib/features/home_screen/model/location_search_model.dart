class LocationSearchModel {
  int? placeId;
  String? licence;
  String? osmType;
  int? osmId;
  String? lat;
  String? lon;
  String? osmClass; // renamed from 'class'
  String? type;
  int? placeRank;
  double? importance;
  String? addresstype;
  String? name;
  String? displayName;
  Address? address;
  List<String> boundingbox = [];

  LocationSearchModel.fromJson(Map<String, dynamic> json) {
    placeId = int.tryParse(json['place_id'].toString());
    licence = json['licence'];
    osmType = json['osm_type'];
    osmId = int.tryParse(json['osm_id'].toString());
    lat = json['lat'];
    lon = json['lon'];
    osmClass = json['class'];
    type = json['type'];
    placeRank = int.tryParse(json['place_rank'].toString());
    importance = double.tryParse(json['importance'].toString());
    addresstype = json['addresstype'];
    name = json['name'];
    displayName = json['display_name'];
    address = json['address'] != null
        ? Address.fromJson(json['address'])
        : null;
    boundingbox = json['boundingbox'] != null
        ? List<String>.from(json['boundingbox'])
        : [];
  }

  Map<String, dynamic> toJson() => {
    'place_id': placeId,
    'licence': licence,
    'osm_type': osmType,
    'osm_id': osmId,
    'lat': lat,
    'lon': lon,
    'class': osmClass,
    'type': type,
    'place_rank': placeRank,
    'importance': importance,
    'addresstype': addresstype,
    'name': name,
    'display_name': displayName,
    'address': address?.toJson(),
    'boundingbox': boundingbox,
  };
}

class Address {
  String? town;
  String? city;
  String? hamlet;
  String? municipality;
  String? county;
  String? state;
  String? postcode;
  String? iso31662Lvl4;
  String? country;
  String? countryCode;

  Address.fromJson(Map<String, dynamic> json) {
    town = json['town'];
    city = json['city'];
    hamlet = json['hamlet'];
    municipality = json['municipality'];
    county = json['county'];
    state = json['state'];
    postcode = json['postcode'];
    iso31662Lvl4 = json['ISO3166-2-lvl4'];
    country = json['country'];
    countryCode = json['country_code'];
  }

  Map<String, dynamic> toJson() => {
    'town': town,
    'city': city,
    'hamlet': hamlet,
    'municipality': municipality,
    'county': county,
    'state': state,
    'postcode': postcode,
    'ISO3166-2-lvl4': iso31662Lvl4,
    'country': country,
    'country_code': countryCode,
  };
}
