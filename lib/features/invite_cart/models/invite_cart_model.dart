import 'package:trinetra_command_center/utils/util.dart';

/// Response of `GET /invite-cart/`.
class InviteCartModel {
  String? status;
  int? count;
  List<InviteCartInvite>? data;

  InviteCartModel({this.status, this.count, this.data});

  InviteCartModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    count = json['count'];
    final rawData = json['data'];
    if (rawData is List) {
      data = rawData
          .whereType<Map<String, dynamic>>()
          .map(InviteCartInvite.fromJson)
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['status'] = status;
    json['count'] = count;
    if (data != null) {
      json['data'] = data!.map((invite) => invite.toJson()).toList();
    }
    return json;
  }
}

class InviteCartInvite {
  int? id;
  String? email;
  int? userTypeId;
  String? userType;
  int? invitedById;
  String? invitedByEmail;
  bool? isUsed;
  bool? isExpired;

  /// UTC. Convert with `.toLocal()` before displaying.
  DateTime? expiresAt;

  /// UTC. Convert with `.toLocal()` before displaying.
  DateTime? createdAt;

  InviteCartInvite({
    this.id,
    this.email,
    this.userTypeId,
    this.userType,
    this.invitedById,
    this.invitedByEmail,
    this.isUsed,
    this.isExpired,
    this.expiresAt,
    this.createdAt,
  });

  InviteCartInvite.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    email = json['email'];
    userTypeId = json['user_type_id'];
    userType = json['user_type'];
    invitedById = json['invited_by_id'];
    invitedByEmail = json['invited_by_email'];
    isUsed = json['is_used'];
    isExpired = json['is_expired'];
    expiresAt = parseUtcDate(json['expires_at']);
    createdAt = parseUtcDate(json['created_at']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['id'] = id;
    json['email'] = email;
    json['user_type_id'] = userTypeId;
    json['user_type'] = userType;
    json['invited_by_id'] = invitedById;
    json['invited_by_email'] = invitedByEmail;
    json['is_used'] = isUsed;
    json['is_expired'] = isExpired;
    json['expires_at'] = expiresAt?.toIso8601String();
    json['created_at'] = createdAt?.toIso8601String();
    return json;
  }
}
