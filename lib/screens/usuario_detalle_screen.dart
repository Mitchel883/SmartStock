import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/sesion_usuario.dart';

/// Detalle de un usuario. Si es el propio usuario logueado, funciona
/// como "Mi perfil" (puede cambiar su correo y contraseña, pidiendo
/// la contraseña actual). Si un Administrador entra al perfil de
/// alguien más, puede editar nombre/correo, resetear su contraseña,
/// cambiar su rol y eliminar la cuenta.
class UsuarioDetalleScreen extends StatefulWidget {
  final Map<String, dynamic> usuario;

  const UsuarioDetalleScreen({super.key, required this.usuario});

  @override
  State<UsuarioDetalleScreen> createState() => _UsuarioDetalleScreenState();
}

class _UsuarioDetalleScreenState extends State<UsuarioDetalleScreen> {
  final _formKey = GlobalKey<FormState>();

  late final nombreController = TextEditingController(
    text: widget.usuario["nombre"] ?? "",
  );
  late final correoController = TextEditingController(
    text: widget.usuario["correo"] ?? "",
  );
  final contrasenaActualController = TextEditingController();
  final nuevaContrasenaController = TextEditingController();
  final confirmarContrasenaController = TextEditingController();

  late String rol = widget.usuario["rol"] ?? "";
  bool guardando = false;
  bool eliminando = false;

  static final RegExp _correoValido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  bool get _esPropio =>
      widget.usuario["id_usuario"].toString() == SesionUsuario.idUsuario;

  bool get _puedeGestionarUsuarios =>
      SesionUsuario.puede("gestionar_usuarios");

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final nueva = nuevaContrasenaController.text;
    final confirmar = confirmarContrasenaController.text;

    if (nueva.isNotEmpty && nueva != confirmar) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Las contraseñas nuevas no coinciden")),
      );
      return;
    }

    if (nueva.isNotEmpty && _esPropio && contrasenaActualController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Escribe tu contraseña actual para cambiarla"),
        ),
      );
      return;
    }

    setState(() => guardando = true);

    final resultado = await ApiService.actualizarPerfil(
      idUsuarioObjetivo: widget.usuario["id_usuario"].toString(),
      nombre: nombreController.text.trim(),
      correo: correoController.text.trim(),
      nuevaContrasena: nueva.isEmpty ? null : nueva,
      contrasenaActual:
          contrasenaActualController.text.isEmpty ? null : contrasenaActualController.text,
    );

    if (!mounted) return;
    setState(() => guardando = false);

    if (resultado["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Perfil actualizado")),
      );
      contrasenaActualController.clear();
      nuevaContrasenaController.clear();
      confirmarContrasenaController.clear();
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resultado["message"]?.toString() ?? "No se pudo actualizar"),
        ),
      );
    }
  }

  Future<void> _cambiarRol() async {
    final nuevoRol = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text("Cambiar rol"),
        children: [
          for (final r in ["Administrador", "Empleado", "Cliente"])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, r),
              child: Text(r),
            ),
        ],
      ),
    );

    if (nuevoRol == null || nuevoRol == rol) return;

    final ok = await ApiService.actualizarRol(
      idUsuario: widget.usuario["id_usuario"].toString(),
      rol: nuevoRol,
    );

    if (!mounted) return;

    if (ok) {
      setState(() => rol = nuevoRol);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Rol actualizado")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo cambiar el rol")),
      );
    }
  }

  Future<void> _eliminar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar usuario"),
        content: Text("¿Eliminar a ${widget.usuario["nombre"]}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    setState(() => eliminando = true);
    final eliminado = await ApiService.eliminarUsuario(
      widget.usuario["id_usuario"].toString(),
    );
    if (!mounted) return;
    setState(() => eliminando = false);

    if (eliminado) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo eliminar el usuario")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esPropio ? "Mi perfil" : "Editar usuario"),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: CircleAvatar(
                radius: 44,
                child: Icon(Icons.person, size: 44),
              ),
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: nombreController,
              decoration: const InputDecoration(
                labelText: "Nombre",
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? "Campo obligatorio" : null,
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: correoController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: "Correo electrónico",
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (v) {
                final valor = v?.trim() ?? '';
                if (valor.isEmpty) return "Campo obligatorio";
                if (!_correoValido.hasMatch(valor)) {
                  return "Ingresa un correo válido";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(label: Text("Rol: $rol")),
            ),

            const Divider(height: 36),
            Text(
              _esPropio ? "Cambiar mi contraseña" : "Restablecer contraseña",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              "Deja estos campos en blanco si no quieres cambiar la contraseña.",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            const SizedBox(height: 12),

            if (_esPropio) ...[
              TextFormField(
                controller: contrasenaActualController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Contraseña actual",
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 14),
            ],

            TextFormField(
              controller: nuevaContrasenaController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Nueva contraseña",
                prefixIcon: Icon(Icons.lock_reset),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: confirmarContrasenaController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Confirmar nueva contraseña",
                prefixIcon: Icon(Icons.lock_reset),
              ),
            ),

            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: guardando ? null : _guardar,
                icon: guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: const Text("Guardar cambios"),
              ),
            ),

            if (!_esPropio && _puedeGestionarUsuarios) ...[
              const Divider(height: 36),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _cambiarRol,
                      icon: const Icon(Icons.verified_user_outlined),
                      label: const Text("Cambiar rol"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: eliminando ? null : _eliminar,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text("Eliminar"),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
