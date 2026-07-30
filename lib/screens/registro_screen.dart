import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final nombreController = TextEditingController();
  final correoController = TextEditingController();
  final passwordController = TextEditingController();

  String rolSeleccionado = "Cliente";

  Future<void> registrar() async {
    print("ROL SELECCIONADO: $rolSeleccionado");

    bool resultado = await ApiService.registrarUsuario(
      nombre: nombreController.text,
      correo: correoController.text,
      contrasena: passwordController.text,
      rol: rolSeleccionado,
    );

    if (resultado) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Usuario registrado")));

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No se pudo registrar")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registro")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(labelText: "Nombre"),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: correoController,
              decoration: const InputDecoration(labelText: "Correo"),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Contraseña"),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: rolSeleccionado,
              decoration: const InputDecoration(labelText: "Rol"),
              items: const [
                DropdownMenuItem(
                  value: "Administrador",
                  child: Text("Administrador"),
                ),
                DropdownMenuItem(value: "Empleado", child: Text("Empleado")),
                DropdownMenuItem(value: "Cliente", child: Text("Cliente")),
              ],
              onChanged: (value) {
                setState(() {
                  rolSeleccionado = value!;
                });
              },
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: registrar,
              child: const Text("Registrar"),
            ),
          ],
        ),
      ),
    );
  }
}
