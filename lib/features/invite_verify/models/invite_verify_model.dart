/// Response of `POST /invite/verify`.
class InviteVerifyModel {
  String? status;
  String? message;
  String? email;
  String? userType;

  InviteVerifyModel({this.status, this.message, this.email, this.userType});

  InviteVerifyModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    email = json['email'];
    userType = json['user_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['status'] = status;
    json['message'] = message;
    json['email'] = email;
    json['user_type'] = userType;
    return json;
  }
}
