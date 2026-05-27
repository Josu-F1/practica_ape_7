class LoginResponse {
  final String token;
  final String usuario;
  final String expiracion;
  LoginResponse({
    required this.token,
    required this.usuario,
    required this.expiracion,
  });
  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json["token"],
      usuario: json["usuario"].toString(),
      expiracion: json["expiracion"],
    );
  }
}
