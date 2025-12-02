import 'user_model.dart';

/// Modelo de respuesta del login
class LoginResponseModel {
  final UserModel data;
  final bool status;
  final String msg;

  const LoginResponseModel({
    required this.data,
    required this.status,
    required this.msg,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      data: UserModel.fromJson(json['data'] as Map<String, dynamic>),
      status: json['status'] as bool? ?? false,
      msg: json['msg'] as String? ?? '',
    );
  }
}

/// Modelo de respuesta genérica del API
class ApiResponseModel {
  final bool status;
  final String message;

  const ApiResponseModel({
    required this.status,
    required this.message,
  });

  factory ApiResponseModel.fromJson(Map<String, dynamic> json) {
    return ApiResponseModel(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? json['msg'] as String? ?? '',
    );
  }
}
