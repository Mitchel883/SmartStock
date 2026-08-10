import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'usuario_detalle_screen.dart';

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
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () async {
                          final actualizo = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UsuarioDetalleScreen(
                                usuario: Map<String, dynamic>.from(usuario),
                              ),
                            ),
                          );
                          if (actualizo == true) cargarUsuarios();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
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
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(usuario["correo"] ?? ""),
                                    const SizedBox(height: 8),
                                    Chip(
                                      avatar: Icon(
                                        Icons.verified_user,
                                        size: 16,
                                        color: rolColor(usuario["rol"] ?? ""),
                                      ),
                                      label: Text(usuario["rol"] ?? ""),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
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
