/// Response of `POST /invite/accept`.
class InviteAcceptModel {
  String? status;
  String? message;
  InviteAcceptUser? user;

  InviteAcceptModel({this.status, this.message, this.user});

  InviteAcceptModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    user = json['user'] != null
        ? InviteAcceptUser.fromJson(json['user'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['status'] = status;
    json['message'] = message;
    if (user != null) {
      json['user'] = user!.toJson();
    }
    return json;
  }
}

class InviteAcceptUser {
  int? id;

  /// Login is case sensitive: log in with exactly this email.
  String? email;
  int? userTypeId;

  InviteAcceptUser({this.id, this.email, this.userTypeId});

  InviteAcceptUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    email = json['email'];
    userTypeId = json['user_type_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['id'] = id;
    json['email'] = email;
    json['user_type_id'] = userTypeId;
    return json;
  }
}
