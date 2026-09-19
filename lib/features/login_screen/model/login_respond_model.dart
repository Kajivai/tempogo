class LoginRespondModel {
  String? role;
  String? token;
  UserInfo? user;

  LoginRespondModel({this.role, this.token, this.user});

  LoginRespondModel.fromJson(Map<String, dynamic> json) {
    role = json['role'];
    token = json['token'];
    user = json['user'] != null ? new UserInfo.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['role'] = this.role;
    data['token'] = this.token;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    return data;
  }
}

class UserInfo {
  int? id;
  String? fullName;
  String? address;
  int? phoneNumber;
  String? email;
  String? tempoPlateNumber;
  String? govIdUrl;
  String? createdAt;
  String? role;

  UserInfo({
    this.id,
    this.fullName,
    this.address,
    this.phoneNumber,
    this.email,
    this.tempoPlateNumber,
    this.govIdUrl,
    this.createdAt,
    this.role,
  });

  UserInfo.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullName = json['full_name'];
    address = json['address'];
    phoneNumber = json['phone_number'];
    email = json['email'];
    tempoPlateNumber = json['tempo_plate_number'];
    govIdUrl = json['gov_id_url'];
    createdAt = json['created_at'];
    role = json['role'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['full_name'] = this.fullName;
    data['address'] = this.address;
    data['phone_number'] = this.phoneNumber;
    data['email'] = this.email;
    data['tempo_plate_number'] = this.tempoPlateNumber;
    data['gov_id_url'] = this.govIdUrl;
    data['created_at'] = this.createdAt;
    data['role'] = this.role;
    return data;
  }
}
