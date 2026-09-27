class LogoutModel {
  String? token;
  String? fcmToken;

  LogoutModel({this.token, this.fcmToken});

  LogoutModel.fromJson(Map<String, dynamic> json) {
    token = json['token'];
    fcmToken = json['fcm_token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['token'] = this.token;
    data['fcm_token'] = this.fcmToken;
    return data;
  }
}
