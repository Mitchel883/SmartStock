import 'package:flutter/material.dart';
import '../services/api_service.dart';

class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({super.key});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
  List usuarios = [];
  List filtrados = [];
  bool cargando = true;
  final buscarController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarUsuarios();
    buscarController.addListener(_filtrar);
  }

  @override
  void dispose() {
    buscarController.dispose();
    super.dispose();
  }

  void _filtrar() {
    final txt = buscarController.text.toLowerCase();
    setState(() {
      filtrados = usuarios.where((u) {
        return (u["nombre"] ?? "").toString().toLowerCase().contains(txt) ||
            (u["correo"] ?? "").toString().toLowerCase().contains(txt);
      }).toList();
    });
  }

  Future<void> cargarUsuarios() async {
    final data = await ApiService.obtenerUsuarios();
    if (!mounted) return;
    setState(() {
      usuarios = data;
      filtrados = data;
      cargando = false;
    });
  }

  Future<void> cambiarRol(String idUsuario, String rolActual) async {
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

    if (nuevoRol == null || nuevoRol == rolActual) return;

    if (await ApiService.actualizarRol(idUsuario: idUsuario, rol: nuevoRol)) {
      await cargarUsuarios();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Rol actualizado")));
      }
    }
  }

  Future<void> eliminarUsuario(String idUsuario, String nombre) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar usuario"),
        content: Text("¿Eliminar a $nombre?"),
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

    if (await ApiService.eliminarUsuario(idUsuario)) {
      await cargarUsuarios();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Usuario eliminado")));
      }
    }
  }

  Color rolColor(String rol) {
    switch (rol) {
      case "Administrador":
        return Colors.red;
      case "Empleado":
        return Colors.blue;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Administración de Usuarios")),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: cargarUsuarios,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: buscarController,
                    decoration: InputDecoration(
                      hintText: "Buscar usuario...",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...filtrados.map((usuario) {
                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(
                                  radius: 26,
                                  child: Icon(Icons.person),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        usuario["nombre"] ?? "",
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(usuario["correo"] ?? ""),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Chip(
                              avatar: Icon(
                                Icons.verified_user,
                                size: 18,
                                color: rolColor(usuario["rol"] ?? ""),
                              ),
                              label: Text(usuario["rol"] ?? ""),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () {
                                    cambiarRol(
                                      usuario["id_usuario"].toString(),
                                      usuario["rol"],
                                    );
                                  },
                                  icon: const Icon(Icons.edit),
                                  label: const Text("Rol"),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.icon(
                                  onPressed: () {
                                    eliminarUsuario(
                                      usuario["id_usuario"].toString(),
                                      usuario["nombre"],
                                    );
                                  },
                                  icon: const Icon(Icons.delete),
                                  label: const Text("Eliminar"),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
