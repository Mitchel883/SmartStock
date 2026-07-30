import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/app_drawer.dart';

class ReportesScreen extends StatefulWidget {
  final String rol;
  const ReportesScreen({super.key, required this.rol});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  Map<String, dynamic> stats = {};
  List movimientos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    try {
      stats = await ApiService.obtenerDashboardStats();
    } catch (_) {}
    try {
      movimientos = await ApiService.obtenerMovimientos();
    } catch (_) {}
    if (mounted) {
      setState(() => cargando = false);
    }
  }

  Widget card(String titulo, dynamic valor, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 30),
            const SizedBox(height: 12),
            Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              "$valor",
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(rol: widget.rol),
      appBar: AppBar(title: const Text("Reportes")),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: cargar,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      card(
                        "Productos",
                        stats["total_productos"] ?? 0,
                        Icons.inventory,
                      ),
                      card(
                        "Usuarios",
                        stats["total_usuarios"] ?? 0,
                        Icons.people,
                      ),
                      card(
                        "Stock bajo",
                        stats["stock_bajo"] ?? 0,
                        Icons.warning_amber,
                      ),
                      card(
                        "Movimientos",
                        stats["total_movimientos"] ?? movimientos.length,
                        Icons.swap_horiz,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Últimos movimientos",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...movimientos
                      .take(10)
                      .map(
                        (m) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.history),
                            title: Text(m["nombre"]?.toString() ?? "Producto"),
                            subtitle: Text(
                              "${m["tipo_movimiento"] ?? ""} • ${m["fecha"] ?? ""}",
                            ),
                            trailing: Text((m["cantidad"] ?? "").toString()),
                          ),
                        ),
                      ),
                ],
              ),
            ),
    );
  }
}
