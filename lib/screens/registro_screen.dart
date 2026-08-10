import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final nombreController = TextEditingController();
  final correoController = TextEditingController();
  final passwordController = TextEditingController();

  bool registrando = false;

  static final RegExp _correoValido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> registrar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => registrando = true);

    // El registro público siempre crea cuentas "Cliente". Roles como
    // Empleado o Administrador solo los asigna un Administrador desde
    // la pantalla de Usuarios.
    bool resultado = await ApiService.registrarUsuario(
      nombre: nombreController.text.trim(),
      correo: correoController.text.trim(),
      contrasena: passwordController.text,
    );

    if (!mounted) return;
    setState(() => registrando = false);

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
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              TextFormField(
                controller: nombreController,
                decoration: const InputDecoration(labelText: "Nombre"),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Campo obligatorio" : null,
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: correoController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: "Correo"),
                validator: (v) {
                  final valor = v?.trim() ?? '';
                  if (valor.isEmpty) return "Campo obligatorio";
                  if (!_correoValido.hasMatch(valor)) {
                    return "Ingresa un correo válido (ej. nombre@correo.com)";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Contraseña"),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Campo obligatorio";
                  if (v.length < 6) {
                    return "Debe tener al menos 6 caracteres";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 8),

              const Text(
                "Tu cuenta se crea como Cliente. Si necesitas acceso de "
                "Empleado o Administrador, pídele a un administrador que "
                "te lo asigne desde Usuarios.",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),

              const SizedBox(height: 20),

              FilledButton(
                onPressed: registrando ? null : registrar,
                child: registrando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Registrar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
