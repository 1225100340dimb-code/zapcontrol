import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:5000';

  static Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // Procesar respuestas del servidor.
  static dynamic _procesarRespuesta(http.Response respuesta) {
    dynamic datos;

    if (respuesta.body.isNotEmpty) {
      try {
        datos = jsonDecode(respuesta.body);
      } catch (_) {
        datos = respuesta.body;
      }
    }

    if (respuesta.statusCode >= 200 && respuesta.statusCode < 300) {
      return datos;
    }

    final mensaje = datos is Map
        ? datos['error'] ?? datos['mensaje'] ?? 'Error en la solicitud'
        : 'Error en la solicitud: ${respuesta.statusCode}';

    throw Exception(mensaje);
  }

  // GET general.
  static Future<dynamic> get(String endpoint) async {
    final respuesta = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
    );

    return _procesarRespuesta(respuesta);
  }

  // POST general.
  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final respuesta = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
      body: jsonEncode(body),
    );

    return _procesarRespuesta(respuesta);
  }

  // PUT general.
  static Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    final respuesta = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
      body: jsonEncode(body),
    );

    return _procesarRespuesta(respuesta);
  }

  // ------------------------------------------
  // CATEGORÍAS
  // ------------------------------------------

  static Future<List<dynamic>> obtenerCategorias() async {
    final datos = await get('/api/categorias');

    if (datos is List) {
      return datos;
    }

    throw Exception('La respuesta de categorías no es válida.');
  }

  // ------------------------------------------
  // PRODUCTOS
  // ------------------------------------------

  static Future<List<dynamic>> obtenerProductosCompletos() async {
    final datos = await get('/api/productos/completos');

    if (datos is List) {
      return datos;
    }

    throw Exception('La respuesta de productos no es válida.');
  }

  static Future<Map<String, dynamic>> obtenerVariantesProducto(
    int idProducto,
  ) async {
    final datos = await get('/api/productos/$idProducto/variantes');

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    throw Exception('La respuesta de variantes del producto no es válida.');
  }

  static Future<dynamic> actualizarProducto({
    required int idProducto,
    required String sku,
    required String marca,
    required String modelo,
    required double precio,
    required int idCategoria,
  }) async {
    return await put('/api/productos/$idProducto', {
      'sku': sku,
      'marca': marca,
      'modelo': modelo,
      'precio': precio,
      'idCategoria': idCategoria,
    });
  }

  // ------------------------------------------
  // MÉTODOS DE PAGO
  // ------------------------------------------

  static Future<List<dynamic>> obtenerMetodosPago() async {
    final datos = await get('/api/metodos-pago');

    if (datos is List) {
      return datos;
    }

    throw Exception('La respuesta de métodos de pago no es válida.');
  }

  // ------------------------------------------
  // VENTAS
  // ------------------------------------------

  static Future<List<dynamic>> obtenerVentas() async {
    final datos = await get('/api/ventas');

    if (datos is List) {
      return datos;
    }

    throw Exception('La respuesta de ventas no es válida.');
  }

  static Future<List<dynamic>> obtenerHistorialVentas() async {
    final datos = await get('/api/ventas');

    if (datos is List) {
      return datos;
    }

    throw Exception('La respuesta del historial no es válida.');
  }

  static Future<Map<String, dynamic>> crearVenta({
    required int idUsuarioVendedor,
    required int idOrigen,
    required List<Map<String, dynamic>> productos,
  }) async {
    final datos = await post('/api/ventas', {
      'idUsuarioVendedor': idUsuarioVendedor,
      'idOrigen': idOrigen,
      'productos': productos,
    });

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    throw Exception('No se pudo interpretar la venta registrada.');
  }

  static Future<Map<String, dynamic>> obtenerDetalleVenta(int idVenta) async {
    final datos = await get('/api/ventas/$idVenta');

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    throw Exception('No se pudo obtener el detalle de la venta.');
  }

  // ------------------------------------------
  // APARTADOS
  // ------------------------------------------

  static Future<List<dynamic>> obtenerApartados() async {
    final datos = await get('/api/apartados');

    if (datos is List) {
      return datos;
    }

    throw Exception('La respuesta de apartados no es válida.');
  }

  static Future<Map<String, dynamic>> obtenerDetalleApartado(
    int idApartado,
  ) async {
    final datos = await get('/api/apartados/$idApartado');

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    throw Exception('No se pudo obtener el detalle del apartado.');
  }

  static Future<Map<String, dynamic>> crearApartado({
    required int idUsuario,
    required String nombreCliente,
    required int diasApartado,
    required List<Map<String, dynamic>> productos,
  }) async {
    final datos = await post('/api/apartados', {
      'idUsuario': idUsuario,
      'nombreCliente': nombreCliente,
      'diasApartado': diasApartado,
      'productos': productos,
    });

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    throw Exception('No se pudo interpretar el apartado registrado.');
  }

  static Future<List<dynamic>> obtenerAbonos(int idApartado) async {
    final datos = await get('/api/apartados/$idApartado/abonos');

    if (datos is List) {
      return datos;
    }

    throw Exception('La respuesta de abonos no es válida.');
  }

  static Future<Map<String, dynamic>> registrarAbono({
    required int idApartado,
    required int idUsuario,
    required int idMetodoPago,
    required double cantidadAbonada,
  }) async {
    final datos = await post('/api/apartados/$idApartado/abonos', {
      'idUsuario': idUsuario,
      'idMetodoPago': idMetodoPago,
      'cantidadAbonada': cantidadAbonada,
    });

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    throw Exception('No se pudo registrar el abono.');
  }

  static Future<dynamic> liquidarApartado(int idApartado) async {
    return await put('/api/apartados/$idApartado/liquidar', {});
  }

  static Future<dynamic> cancelarApartado({
    required int idApartado,
    required int idUsuario,
  }) async {
    return await put('/api/apartados/$idApartado/cancelar', {
      'idUsuario': idUsuario,
    });
  }
}
