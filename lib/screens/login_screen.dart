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

  Future<void> ingresar() async {
    if (correoController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    final usuario = await ApiService.login(
      correoController.text.trim(),
      passwordController.text,
    );

    if (!mounted) return;

    setState(() {
      _loading = false;
    });

    if (usuario != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Bienvenido ${usuario["nombre"]}")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen(rol: usuario["rol"])),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Correo o contraseña incorrectos")),
      );
    }
  }
}
