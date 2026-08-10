import 'permisos.dart';

// ============================================================
// sesion_usuario.dart
// Guarda quién inició sesión y su token, en memoria, mientras
// la app está abierta. api_service.dart lo lee para mandar
// id_usuario+token en cada petición protegida, y las pantallas
// lo usan para preguntar "¿este usuario puede hacer X?" en vez
// de comparar el string del rol a mano.
// ============================================================
class SesionUsuario {
  static Map<String, dynamic>? usuario;
  static String? token;

  static void iniciar(Map<String, dynamic> u, String t) {
    usuario = u;
    token = t;
  }

  static void cerrar() {
    usuario = null;
    token = null;
  }

  static bool get activa => usuario != null && token != null;

  static String get rol => (usuario?["rol"] ?? "").toString();
  static String get nombre => (usuario?["nombre"] ?? "").toString();
  static String get correo => (usuario?["correo"] ?? "").toString();
  static String get idUsuario => (usuario?["id_usuario"] ?? "").toString();

  static bool puede(String permiso) => Permisos.tiene(rol, permiso);
}
