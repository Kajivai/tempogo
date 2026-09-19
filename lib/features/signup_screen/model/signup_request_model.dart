class SignupRequestModel {
  String? fullName;
  String? address;
  String? role;
  int? phoneNumber;
  String? email;
  String? password;
  String? governmentIdNumber;
  String? tempoPlateNumber;
  String? govIdUrl;
  String? fcm_token;

  SignupRequestModel({
    this.fullName,
    this.address,
    this.phoneNumber,
    this.email,
    this.password,
    this.governmentIdNumber,
    this.tempoPlateNumber,
    this.govIdUrl,
    this.role,
    this.fcm_token,
  });

  SignupRequestModel.fromJson(Map<String, dynamic> json) {
    fullName = json['fullName'];
    address = json['address'];
    role = json['role'];
    phoneNumber = json['phoneNumber'];
    email = json['email'];
    password = json['password'];
    governmentIdNumber = json['governmentIdNumber'];
    tempoPlateNumber = json['tempoPlateNumber'];
    govIdUrl = json['govIdUrl'];
    fcm_token = json['fcm_token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fullName'] = this.fullName;
    data['address'] = this.address;
    data['role'] = this.role;
    data['phoneNumber'] = this.phoneNumber;
    data['email'] = this.email;
    data['password'] = this.password;
    data['governmentIdNumber'] = this.governmentIdNumber;
    data['tempoPlateNumber'] = this.tempoPlateNumber;
    data['govIdUrl'] = this.govIdUrl;
    data['fcm_token'] = this.fcm_token;
    return data;
  }
}
