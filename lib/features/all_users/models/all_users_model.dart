/// Response of `GET /all-users/`.
class AllUsersModel {
  String? status;
  int? count;
  List<AllUsersUser>? data;

  AllUsersModel({this.status, this.count, this.data});

  AllUsersModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    count = json['count'];
    final rawData = json['data'];
    if (rawData is List) {
      data = rawData
          .whereType<Map<String, dynamic>>()
          .map(AllUsersUser.fromJson)
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['status'] = status;
    json['count'] = count;
    if (data != null) {
      json['data'] = data!.map((user) => user.toJson()).toList();
    }
    return json;
  }
}

class AllUsersUser {
  int? id;
  String? email;
  int? userTypeId;
  String? userType;
  String? createdAt;

  AllUsersUser({
    this.id,
    this.email,
    this.userTypeId,
    this.userType,
    this.createdAt,
  });

  AllUsersUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    email = json['email'];
    userTypeId = json['user_type_id'];
    userType = json['user_type'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['id'] = id;
    json['email'] = email;
    json['user_type_id'] = userTypeId;
    json['user_type'] = userType;
    json['created_at'] = createdAt;
    return json;
  }
}
