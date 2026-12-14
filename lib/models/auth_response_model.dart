class AuthResponseModel {
  final String status;
  final String message;
  final dynamic data;

  AuthResponseModel({
    required this.status,
    required this.message,
    this.data
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      status: json['STATUS'] ?? 'FAILED',
      message: json['MESSAGE'] ?? '',
      data: json['DATA'],
    );
  }

  bool get isSuccess => status == 'SUCCESS';
}