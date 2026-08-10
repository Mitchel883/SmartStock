import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:http_parser/http_parser.dart';
import 'sesion_usuario.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.100.60/smartstock_api';

  // Campos de sesión (id_usuario + token) que se agregan a toda
  // petición protegida, para que el servidor sepa quién llama y
  // qué permisos tiene. Antes ningún endpoint sabía quién lo
  // llamaba, así que no podía validar nada.
  static Map<String, String> get _authFields => {
    'id_usuario': SesionUsuario.idUsuario,
    'token': SesionUsuario.token ?? '',
  };

  static Future<List<dynamic>> obtenerProductos() async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/get_productos.php',
      ).replace(queryParameters: _authFields),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al cargar productos');
    }
  }

  static Future<bool> agregarProducto({
    required String nombre,
    required String categoria,
    required String color,
    required String precio,
    required Map<String, int> tallas,
    File? imagen,
  }) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/insert_producto.php'),
    );

    request.fields['nombre'] = nombre;
    request.fields['categoria'] = categoria;
    request.fields['color'] = color;
    request.fields['precio'] = precio;
    request.fields['tallas'] = jsonEncode(
      tallas.entries.map((e) => {'talla': e.key, 'stock': e.value}).toList(),
    );
    request.fields.addAll(_authFields);

    if (imagen != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'imagen',
          imagen.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
    }

    var response = await request.send();

    var respuesta = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final data = jsonDecode(respuesta);
      return data["success"] == true;
    }

    return false;
  }

  static Future<bool> actualizarProducto({
    required String idProducto,
    required String nombre,
    required String categoria,
    required String color,
    required String precio,
    required Map<String, int> tallas,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/actualizar_producto.php'),
      body: {
        'id_producto': idProducto,
        'nombre': nombre,
        'categoria': categoria,
        'color': color,
        'precio': precio,
        'tallas': jsonEncode(
          tallas.entries
              .map((e) => {'talla': e.key, 'stock': e.value})
              .toList(),
        ),
        ..._authFields,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }

    return false;
  }

  static Future<bool> eliminarProducto(String idProducto) async {
    final response = await http.post(
      Uri.parse('$baseUrl/eliminar_producto.php'),
      body: {'id_producto': idProducto, ..._authFields},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }

    return false;
  }

  static Future<Map<String, dynamic>?> buscarProducto(String idProducto) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/buscar_producto.php',
      ).replace(queryParameters: {'id_producto': idProducto, ..._authFields}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        return Map<String, dynamic>.from(data["producto"]);
      }
    }

    return null;
  }

  /// Inicia sesión y guarda el usuario + token en [SesionUsuario].
  /// Regresa el mapa del usuario si el login fue exitoso, o null.
  static Future<Map<String, dynamic>?> login(
    String correo,
    String contrasena,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login.php'),
      body: {'correo': correo, 'contrasena': contrasena},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        final usuario = Map<String, dynamic>.from(data["usuario"]);
        final token = data["token"].toString();
        SesionUsuario.iniciar(usuario, token);
        return usuario;
      }
    }

    return null;
  }

  static Future<void> cerrarSesion() async {
    if (SesionUsuario.activa) {
      try {
        await http.post(
          Uri.parse('$baseUrl/cerrar_sesion.php'),
          body: _authFields,
        );
      } catch (_) {
        // Si no hay red, igual limpiamos la sesión local.
      }
    }
    SesionUsuario.cerrar();
  }

  /// Registra una cuenta nueva. Siempre queda como "Cliente";
  /// el servidor ignora cualquier otro rol que se intente mandar.
  static Future<bool> registrarUsuario({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/registro.php'),
      body: {'nombre': nombre, 'correo': correo, 'contrasena': contrasena},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }

    return false;
  }

  static Future<List<dynamic>> obtenerUsuarios() async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/get_usuarios.php',
      ).replace(queryParameters: _authFields),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("Error al cargar usuarios");
  }

  static Future<bool> actualizarRol({
    required String idUsuario,
    required String rol,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/actualizar_rol.php'),
      body: {'id_usuario': idUsuario, 'rol': rol, ..._authFields},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["success"] == true;
    }

    return false;
  }

  static Future<bool> eliminarUsuario(String idUsuario) async {
    final response = await http.post(
      Uri.parse('$baseUrl/eliminar_usuario.php'),
      body: {'id_usuario': idUsuario, ..._authFields},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["success"] == true;
    }

    return false;
  }

  /// Actualiza nombre/correo/contraseña de [idUsuarioObjetivo]. Si es el
  /// propio usuario logueado, se debe mandar [contrasenaActual] cuando
  /// se manda [nuevaContrasena]. Regresa un mapa con "success" y,
  /// opcionalmente, "message" de error.
  static Future<Map<String, dynamic>> actualizarPerfil({
    required String idUsuarioObjetivo,
    required String nombre,
    required String correo,
    String? nuevaContrasena,
    String? contrasenaActual,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/actualizar_perfil.php'),
      body: {
        'id_usuario_objetivo': idUsuarioObjetivo,
        'nombre': nombre,
        'correo': correo,
        if (nuevaContrasena != null && nuevaContrasena.isNotEmpty)
          'nueva_contrasena': nuevaContrasena,
        if (contrasenaActual != null && contrasenaActual.isNotEmpty)
          'contrasena_actual': contrasenaActual,
        ..._authFields,
      },
    );

    if (response.statusCode != 200) {
      return {"success": false, "message": "Error de conexión"};
    }

    final data = jsonDecode(response.body);

    // Si actualizaste tu propia contraseña, el servidor manda un token
    // nuevo (el anterior queda inválido) — hay que guardarlo, si no la
    // sesión se rompe con el siguiente request.
    if (data["success"] == true &&
        data["token"] != null &&
        idUsuarioObjetivo == SesionUsuario.idUsuario) {
      SesionUsuario.iniciar(
        Map<String, dynamic>.from(data["usuario"]),
        data["token"].toString(),
      );
    }

    return Map<String, dynamic>.from(data);
  }

  static Future<bool> registrarMovimiento({
    required String idTalla,
    required String tipoMovimiento,
    required String cantidad,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/registrar_movimiento.php"),
      body: {
        "id_talla": idTalla,
        "tipo_movimiento": tipoMovimiento,
        "cantidad": cantidad,
        ..._authFields,
      },
    );

    final data = jsonDecode(response.body);

    return data["success"] == true;
  }

  static Future<List> obtenerMovimientos() async {
    final response = await http.get(
      Uri.parse(
        "$baseUrl/get_movimientos.php",
      ).replace(queryParameters: _authFields),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }

  static Future<Map<String, dynamic>> obtenerDashboardStats() async {
    final response = await http.get(
      Uri.parse(
        "$baseUrl/dashboard_stats.php",
      ).replace(queryParameters: _authFields),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    }

    return {
      "productos": 0,
      "usuarios": 0,
      "movimientosHoy": 0,
      "stockBajo": 0,
      "ventasHoy": 0,
    };
  }

  static Future<List> obtenerStockBajo() async {
    final response = await http.get(
      Uri.parse(
        "$baseUrl/get_stock_bajo.php",
      ).replace(queryParameters: _authFields),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }
}
