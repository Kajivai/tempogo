class LoginRequestModel {
  String? email;
  String? password;
  String? fcm_token;

  LoginRequestModel({this.email, this.password, this.fcm_token});

  LoginRequestModel.fromJson(Map<String, dynamic> json) {
    email = json['email'];
    password = json['password'];
    fcm_token = json['fcm_token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['email'] = this.email;
    data['password'] = this.password;
    data['fcm_token'] = this.fcm_token;
    return data;
  }
}
