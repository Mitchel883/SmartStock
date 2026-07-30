import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:http_parser/http_parser.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.100.61/smartstock_api';

  static Future<List<dynamic>> obtenerProductos() async {
    final response = await http.get(Uri.parse('$baseUrl/get_productos.php'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al cargar productos');
    }
  }

  static Future<bool> agregarProducto({
    required String nombre,
    required String categoria,
    required String talla,
    required String color,
    required String precio,
    required String stock,
    File? imagen,
  }) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/insert_producto.php'),
    );

    request.fields['nombre'] = nombre;
    request.fields['categoria'] = categoria;
    request.fields['talla'] = talla;
    request.fields['color'] = color;
    request.fields['precio'] = precio;
    request.fields['stock'] = stock;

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

    print(respuesta);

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
    required String talla,
    required String color,
    required String precio,
    required String stock,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/actualizar_producto.php'),
      body: {
        'id_producto': idProducto,
        'nombre': nombre,
        'categoria': categoria,
        'talla': talla,
        'color': color,
        'precio': precio,
        'stock': stock,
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
      body: {'id_producto': idProducto},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }

    return false;
  }

  // NUEVO MÉTODO
  static Future<Map<String, dynamic>?> buscarProducto(String idProducto) async {
    final response = await http.get(
      Uri.parse('$baseUrl/buscar_producto.php?id_producto=$idProducto'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        return Map<String, dynamic>.from(data["producto"]);
      }
    }

    return null;
  }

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
        return data["usuario"];
      }
    }

    return null;
  }

  static Future<bool> registrarUsuario({
    required String nombre,
    required String correo,
    required String contrasena,
    required String rol,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/registro.php'),
      body: {
        'nombre': nombre,
        'correo': correo,
        'contrasena': contrasena,
        'rol': rol,
      },
    );
    print("STATUS: ${response.statusCode}");
    print("BODY:");
    print(response.body);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    }

    return false;
  }

  static Future<List<dynamic>> obtenerUsuarios() async {
    final response = await http.get(Uri.parse('$baseUrl/get_usuarios.php'));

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
      body: {'id_usuario': idUsuario, 'rol': rol},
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
      body: {'id_usuario': idUsuario},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["success"] == true;
    }

    return false;
  }

  static Future<bool> registrarMovimiento({
    required String idProducto,
    required String tipoMovimiento,
    required String cantidad,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/registrar_movimiento.php"),
      body: {
        "id_producto": idProducto,
        "tipo_movimiento": tipoMovimiento,
        "cantidad": cantidad,
      },
    );

    final data = jsonDecode(response.body);

    return data["success"] == true;
  }

  static Future<List> obtenerMovimientos() async {
    final response = await http.get(Uri.parse("$baseUrl/get_movimientos.php"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }

  static Future<Map<String, dynamic>> obtenerDashboardStats() async {
    final response = await http.get(Uri.parse("$baseUrl/dashboard_stats.php"));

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
    final response = await http.get(Uri.parse("$baseUrl/get_stock_bajo.php"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }
}
