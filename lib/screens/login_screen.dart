import 'package:flutter/material.dart';
import 'package:flutter_example_app/screens/dashboard_screen.dart';
import 'package:flutter_example_app/screens/registro_screen.dart';
import 'package:flutter_example_app/services/api_service.dart';
import 'package:flutter_example_app/widgets/custom_button.dart';
import 'package:flutter_example_app/widgets/custom_text_field.dart';
import 'package:flutter_example_app/widgets/login_header.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final correoController = TextEditingController();
  final passwordController = TextEditingController();

  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const LoginHeader(),

                      const SizedBox(height: 35),

                      CustomTextField(
                        controller: correoController,
                        label: "Correo electrónico",
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 18),

                      CustomTextField(
                        controller: passwordController,
                        label: "Contraseña",
                        icon: Icons.lock_outline,
                        obscureText: true,
                      ),

                      const SizedBox(height: 28),

                      CustomButton(
                        text: "Iniciar sesión",
                        icon: Icons.login,
                        loading: _loading,
                        onPressed: ingresar,
                      ),

                      const SizedBox(height: 18),

                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegistroScreen(),
                            ),
                          );
                        },
                        child: const Text("Crear una cuenta"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static final RegExp _correoValido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> ingresar() async {
    if (correoController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    if (!_correoValido.hasMatch(correoController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ingresa un correo con formato válido")),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    Map<String, dynamic>? usuario;
    String? errorConexion;

    try {
      usuario = await ApiService.login(
        correoController.text.trim(),
        passwordController.text,
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      // Antes, si el servidor no respondía (IP equivocada, red distinta,
      // XAMPP apagado, etc.), el botón se quedaba girando para siempre
      // sin avisar nada. Ahora, a los 10 segundos se rinde y muestra
      // un mensaje claro.
      errorConexion =
          "No se pudo conectar al servidor. Revisa que tu teléfono/emulador "
          "y tu servidor estén en la misma red, y que la IP en "
          "api_service.dart sea la correcta.";
    }

    if (!mounted) return;

    setState(() {
      _loading = false;
    });

    if (errorConexion != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorConexion)));
      return;
    }

    if (usuario != null) {
      final u = usuario; // variable aparte: Dart no deja usar el tipo
      // "no nulo" dentro de un closure (el builder de
      // abajo) si sigues usando la variable original.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Bienvenido ${u["nombre"]}")));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen(rol: u["rol"])),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Correo o contraseña incorrectos")),
      );
    }
  }
}
