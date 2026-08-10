import 'package:flutter/material.dart';
import '../screens/dashboard_screen.dart';
import '../screens/home_screen.dart';
import '../screens/inventario_screen.dart';
import '../screens/reportes_screen.dart';
import '../screens/usuarios_screen.dart';
import '../screens/login_screen.dart';
import '../services/api_service.dart';
import '../services/sesion_usuario.dart';

class AppDrawer extends StatelessWidget {
  final String rol;

  const AppDrawer({super.key, required this.rol});

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget page,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return NavigationDrawer(
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 38,
          child: Icon(Icons.inventory_2, size: 38),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'SMARTSTOCK',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        Center(
          child: Text(rol, style: const TextStyle(color: Colors.grey)),
        ),
        const Divider(),
        _item(
          context,
          icon: Icons.dashboard,
          title: 'Dashboard',
          page: DashboardScreen(rol: rol),
        ),
        _item(
          context,
          icon: Icons.inventory,
          title: 'Productos',
          page: HomeScreen(rol: rol),
        ),
        if (SesionUsuario.puede("ver_inventario"))
          _item(
            context,
            icon: Icons.warehouse,
            title: 'Inventario',
            page: const InventarioScreen(),
          ),
        if (SesionUsuario.puede("gestionar_usuarios"))
          _item(
            context,
            icon: Icons.people,
            title: 'Usuarios',
            page: const UsuariosScreen(),
          ),
        if (SesionUsuario.puede("ver_reportes"))
          _item(
            context,
            icon: Icons.bar_chart,
            title: 'Reportes',
            page: ReportesScreen(rol: rol),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Cerrar sesión'),
          onTap: () async {
            await ApiService.cerrarSesion();
            if (!context.mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (_) => false,
            );
          },
        ),
      ],
    );
  }
}
