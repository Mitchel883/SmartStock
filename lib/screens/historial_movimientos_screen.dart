import 'package:flutter/material.dart';
import '../services/api_service.dart';

class HistorialMovimientosScreen extends StatefulWidget {
  const HistorialMovimientosScreen({super.key});

  @override
  State<HistorialMovimientosScreen> createState() =>
      _HistorialMovimientosScreenState();
}

class _HistorialMovimientosScreenState
    extends State<HistorialMovimientosScreen> {
  List movimientos = [];
  List filtrados = [];
  bool cargando = true;
  final TextEditingController buscarController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarMovimientos();
    buscarController.addListener(_filtrar);
  }

  @override
  void dispose() {
    buscarController.dispose();
    super.dispose();
  }

  Future<void> cargarMovimientos() async {
    final data = await ApiService.obtenerMovimientos();
    if (!mounted) return;
    setState(() {
      movimientos = data;
      filtrados = data;
      cargando = false;
    });
  }

  void _filtrar() {
    final t = buscarController.text.toLowerCase();
    setState(() {
      filtrados = movimientos.where((m) {
        return (m["nombre"] ?? "").toString().toLowerCase().contains(t) ||
            (m["tipo_movimiento"] ?? "").toString().toLowerCase().contains(t);
      }).toList();
    });
  }

  Color colorMovimiento(String tipo) {
    switch (tipo) {
      case "Entrada":
        return Colors.green;
      case "Salida":
        return Colors.orange;
      case "Venta":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData iconoMovimiento(String tipo) {
    switch (tipo) {
      case "Entrada":
        return Icons.south;
      case "Salida":
        return Icons.north;
      case "Venta":
        return Icons.shopping_cart_checkout;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Historial de movimientos")),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: cargarMovimientos,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: buscarController,
                    decoration: InputDecoration(
                      hintText: "Buscar movimiento...",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (filtrados.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 80),
                      child: Center(
                        child: Text("No hay movimientos registrados"),
                      ),
                    ),
                  ...filtrados.map((movimiento) {
                    final tipo = movimiento["tipo_movimiento"].toString();
                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      margin: const EdgeInsets.only(bottom: 14),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundColor: colorMovimiento(tipo),
                          child: Icon(
                            iconoMovimiento(tipo),
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          movimiento["talla"] != null &&
                                  movimiento["talla"].toString().isNotEmpty
                              ? "${movimiento["nombre"]} • Talla ${movimiento["talla"]}"
                              : movimiento["nombre"].toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Cantidad: ${movimiento["cantidad"]}"),
                              const SizedBox(height: 4),
                              Text(movimiento["fecha"].toString()),
                              if ((movimiento["usuario_nombre"] ?? "")
                                  .toString()
                                  .isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  "Por: ${movimiento["usuario_nombre"]}"
                                  "${movimiento["usuario_rol"] != null ? " (${movimiento["usuario_rol"]})" : ""}",
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        trailing: Chip(
                          label: Text(tipo),
                          avatar: Icon(
                            iconoMovimiento(tipo),
                            color: colorMovimiento(tipo),
                            size: 16,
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
