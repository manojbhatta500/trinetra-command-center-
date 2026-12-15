class MyCred {
  String? status;
  User? user;

  MyCred({this.status, this.user});

  MyCred.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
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
  String? userType;

  User({this.id, this.email, this.userTypeId, this.userType});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    email = json['email'];
    userTypeId = json['user_type_id'];
    userType = json['user_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['email'] = this.email;
    data['user_type_id'] = this.userTypeId;
    data['user_type'] = this.userType;
    return data;
  }
}
