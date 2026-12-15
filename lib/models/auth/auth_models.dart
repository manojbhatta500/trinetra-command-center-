class EmailLoginModel {
  String? status;
  String? accessToken;
  String? tokenType;
  User? user;

  EmailLoginModel({this.status, this.accessToken, this.tokenType, this.user});

  EmailLoginModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    accessToken = json['access_token'];
    tokenType = json['token_type'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['access_token'] = this.accessToken;
    data['token_type'] = this.tokenType;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    return data;
  }
}

class User {
  int? id;
  String? email;
  int? userTypeId;

  User({this.id, this.email, this.userTypeId});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    email = json['email'];
    userTypeId = json['user_type_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['email'] = this.email;
    data['user_type_id'] = this.userTypeId;
    return data;
  }
}
