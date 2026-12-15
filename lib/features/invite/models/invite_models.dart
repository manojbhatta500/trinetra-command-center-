/// Response of `GET /user-types/`.
class InviteUserTypesModel {
  String? status;
  int? count;
  List<InviteUserType>? data;

  InviteUserTypesModel({this.status, this.count, this.data});

  InviteUserTypesModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    count = json['count'];
    final rawData = json['data'];
    if (rawData is List) {
      data = rawData
          .whereType<Map<String, dynamic>>()
          .map(InviteUserType.fromJson)
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['status'] = status;
    json['count'] = count;
    if (data != null) {
      json['data'] = data!.map((type) => type.toJson()).toList();
    }
    return json;
  }
}

class InviteUserType {
  int? id;
  String? name;
  String? desc;

  InviteUserType({this.id, this.name, this.desc});

  InviteUserType.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    desc = json['desc'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['id'] = id;
    json['name'] = name;
    json['desc'] = desc;
    return json;
  }
}

/// Body of `POST /invite/`.
class CreateInvitePayload {
  final String email;
  final int userTypeId;

  const CreateInvitePayload({required this.email, required this.userTypeId});

  Map<String, dynamic> toJson() => {
        'email': email,
        'user_type_id': userTypeId,
      };
}

/// Response of `POST /invite/`. The API docs don't describe the success
/// body, so only the common `status` / `message` keys are read, if present.
class CreateInviteResponse {
  String? status;
  String? message;

  CreateInviteResponse({this.status, this.message});

  CreateInviteResponse.fromJson(Map<String, dynamic> json) {
    status = json['status']?.toString();
    final rawMessage = json['message'] ?? json['detail'];
    message = rawMessage is String ? rawMessage : null;
  }
}
