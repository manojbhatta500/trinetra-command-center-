class EmailLoginModel {
  final bool? success;
  final String? message;
  final String? token;

  EmailLoginModel({this.success, this.message, this.token});

  factory EmailLoginModel.fromJson(Map<String, dynamic> json) {
    return EmailLoginModel(
      success: json['success'],
      message: json['message'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'message': message,
        'token': token,
      };
}


