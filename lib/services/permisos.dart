// ============================================================
// permisos.dart
// Espejo de smartstock_api/permisos.php. Debe tener EXACTAMENTE
// los mismos permisos por rol. La app usa esto para mostrar/
// ocultar botones; el servidor usa su copia para bloquear la
// petición aunque alguien se salte la app. Los dos deben existir:
// ocultar un botón no es seguridad real si el servidor no valida.
// ============================================================

class Permisos {
  static const Map<String, List<String>> _porRol = {
    "Administrador": [
      "ver_productos",
      "gestionar_productos",
      "eliminar_productos",
      "ver_inventario",
      "registrar_movimiento_stock",
      "ver_historial_completo",
      "gestionar_usuarios",
      "ver_reportes",
      "ver_dashboard_completo",
    ],
    "Empleado": [
      "ver_productos",
      "gestionar_productos",
      "ver_inventario",
      "registrar_movimiento_stock",
      "ver_historial_completo",
      "ver_dashboard_completo",
    ],
    "Cliente": [
      "ver_productos",
      "comprar_producto",
      "ver_historial_propio",
      "editar_perfil_propio",
    ],
  };

  static bool tiene(String rol, String permiso) {
    return (_porRol[rol] ?? const []).contains(permiso);
  }
}
