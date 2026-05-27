import 'package:flutter/material.dart';
import '../main.dart';
import '../models/login_request.dart';
import '../services/auth_service.dart';
import '../pages/carrito_page.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usuarioCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final AuthService authService = AuthService();
  bool cargando = false;
  String mensaje = "";
  Future<void> iniciarSesion() async {
    setState(() {
      cargando = true;
      mensaje = "";
    });
    try {
      final request = LoginRequest(
        usuario: usuarioCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );
      final response = await authService.login(request);
      tokenGlobal = response.token;
      if (!mounted) return;
      print("Token recibido: $tokenGlobal , login correcto");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const CarritoPage()),
      );
    } catch (e) {
      setState(() {
        mensaje = "Usuario o contraseña incorrectos";
      });
    } finally {
      setState(() {
        cargando = false;
      });
    }
  }

  @override
  void dispose() {
    usuarioCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login con Token")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: usuarioCtrl,
              decoration: const InputDecoration(
                labelText: "Usuario",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Contraseña",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: cargando ? null : iniciarSesion,
              child: Text(cargando ? "Validando..." : "INICIAR SESIÓN"),
            ),
            const SizedBox(height: 20),
            Text(mensaje, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}
