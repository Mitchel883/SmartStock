import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/sesion_usuario.dart';
import '../widgets/dashboard_stat_card.dart';

import 'home_screen.dart';
import 'inventario_screen.dart';
import 'historial_movimientos_screen.dart';
import 'login_screen.dart';
import 'usuarios_screen.dart';
import 'usuario_detalle_screen.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/section_title.dart';
import 'reportes_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String rol;

  const DashboardScreen({super.key, required this.rol});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic> stats = {
    "productos": 0,
    "usuarios": 0,
    "movimientosHoy": 0,
    "stockBajo": 0,
    "ventasHoy": 0,
  };

  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarDashboard();
  }

  Future<void> cargarDashboard() async {
    final datos = await ApiService.obtenerDashboardStats();

    setState(() {
      stats = datos;
      cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final puedeVerDashboard = SesionUsuario.puede("ver_dashboard_completo");
    final puedeUsuarios = SesionUsuario.puede("gestionar_usuarios");
    final puedeInventario = SesionUsuario.puede("ver_inventario");
    final puedeHistorial = SesionUsuario.puede("ver_historial_completo") ||
        SesionUsuario.puede("ver_historial_propio");
    final puedeReportes = SesionUsuario.puede("ver_reportes");

    return Scaffold(
      appBar: AppBar(
        title: const Text("SmartStock"),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: "Mi perfil",
            onPressed: () {
              if (SesionUsuario.usuario == null) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UsuarioDetalleScreen(
                    usuario: SesionUsuario.usuario!,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Actualizar",
            onPressed: cargarDashboard,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ApiService.cerrarSesion();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: cargarDashboard,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (puedeVerDashboard) ...[
              const SectionTitle(
                title: "Resumen General",
                subtitle: "Estado actual del sistema",
              ),

              const SizedBox(height: 15),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
                children: [
                  DashboardStatCard(
                    icon: Icons.inventory_2,
                    title: "Productos",
                    value: stats["productos"].toString(),
                    color: Colors.blue,
                  ),
                  DashboardStatCard(
                    icon: Icons.people,
                    title: "Usuarios",
                    value: stats["usuarios"].toString(),
                    color: Colors.green,
                  ),
                  DashboardStatCard(
                    icon: Icons.swap_horiz,
                    title: "Movimientos",
                    value: stats["movimientosHoy"].toString(),
                    color: Colors.orange,
                  ),
                  DashboardStatCard(
                    icon: Icons.warning_amber,
                    title: "Stock Bajo",
                    value: stats["stockBajo"].toString(),
                    color: Colors.red,
                  ),
                  DashboardStatCard(
                    icon: Icons.point_of_sale,
                    title: "Ventas",
                    value: stats["ventasHoy"].toString(),
                    color: Colors.purple,
                  ),
                ],
              ),
              const SizedBox(height: 25),

              const Divider(),

              const SizedBox(height: 20),
            ],

            const SectionTitle(
              title: "Accesos rápidos",
              subtitle: "Selecciona un módulo",
            ),

            const SizedBox(height: 15),

            GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1,
              children: [
                QuickActionCard(
                  title: "Productos",
                  icon: Icons.inventory_2,
                  color: Colors.blue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HomeScreen(rol: widget.rol),
                      ),
                    );
                  },
                ),

                if (puedeUsuarios)
                  QuickActionCard(
                    title: "Usuarios",
                    icon: Icons.people,
                    color: Colors.green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const UsuariosScreen(),
                        ),
                      );
                    },
                  ),

                if (puedeInventario)
                  QuickActionCard(
                    title: "Inventario",
                    icon: Icons.warehouse,
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const InventarioScreen(),
                        ),
                      );
                    },
                  ),

                if (puedeHistorial)
                  QuickActionCard(
                    title: "Historial",
                    icon: Icons.history,
                    color: Colors.deepPurple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HistorialMovimientosScreen(),
                        ),
                      );
                    },
                  ),

                if (puedeReportes)
                  QuickActionCard(
                    title: "Reportes",
                    icon: Icons.bar_chart,
                    color: Colors.red,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReportesScreen(rol: widget.rol),
                        ),
                      );
                    },
                  ),
              ],
            ),

            const SizedBox(height: 30),

            Center(
              child: Column(
                children: const [
                  Text(
                    "SmartStock v1.0",
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Sistema Inteligente de Inventario",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
