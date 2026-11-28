
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:5000';

  static Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  static dynamic _procesarRespuesta(http.Response respuesta) {
    dynamic datos;

    if (respuesta.body.isNotEmpty) {
      try {
        datos = jsonDecode(respuesta.body);
      } catch (_) {
        datos = null;
      }
    }

    if (respuesta.statusCode >= 200 &&
        respuesta.statusCode < 300) {
      return datos;
    }

    if (datos is Map && datos['mensaje'] != null) {
      throw Exception(datos['mensaje'].toString());
    }

    throw Exception(
      'Error en la solicitud: ${respuesta.statusCode}',
    );
  }

  // =========================
  // VENTAS
  // =========================

  static Future<List<dynamic>> obtenerVentas() async {
    final respuesta = await http.get(
      Uri.parse('$baseUrl/api/ventas'),
      headers: _headers,
    );

    final datos = _procesarRespuesta(respuesta);

    if (datos is List) return datos;

    throw Exception('La respuesta de ventas no es una lista');
  }

  // =========================
  // APARTADOS
  // =========================

  static Future<List<dynamic>> obtenerApartados() async {
    final respuesta = await http.get(
      Uri.parse('$baseUrl/api/apartados'),
      headers: _headers,
    );

    final datos = _procesarRespuesta(respuesta);

    if (datos is List) return datos;

    throw Exception('La respuesta de apartados no es una lista');
  }

  static Future<Map<String, dynamic>> obtenerDetalleApartado(
    int idApartado,
  ) async {
    final respuesta = await http.get(
      Uri.parse('$baseUrl/api/apartados/$idApartado'),
      headers: _headers,
    );

    final datos = _procesarRespuesta(respuesta);

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    throw Exception('La respuesta del apartado no es válida');
  }

  static Future<Map<String, dynamic>> crearApartado({
    required int idUsuario,
    required String nombreCliente,
    required int diasApartado,
    required List<Map<String, dynamic>> productos,
  }) async {
    final respuesta = await http.post(
      Uri.parse('$baseUrl/api/apartados'),
      headers: _headers,
      body: jsonEncode({
        'idUsuario': idUsuario,
        'nombreCliente': nombreCliente,
        'diasApartado': diasApartado,
        'productos': productos,
      }),
    );

    final datos = _procesarRespuesta(respuesta);

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    throw Exception('La respuesta al crear el apartado no es válida');
  }

  // =========================
  // ABONOS
  // =========================

  static Future<List<dynamic>> obtenerAbonos(
    int idApartado,
  ) async {
    final respuesta = await http.get(
      Uri.parse('$baseUrl/api/apartados/$idApartado/abonos'),
      headers: _headers,
    );

    final datos = _procesarRespuesta(respuesta);

    if (datos is List) return datos;

    throw Exception('La respuesta de abonos no es una lista');
  }

  static Future<Map<String, dynamic>> registrarAbono({
    required int idApartado,
    required int idUsuario,
    required int idMetodoPago,
    required double cantidadAbonada,
  }) async {
    final respuesta = await http.post(
      Uri.parse('$baseUrl/api/apartados/$idApartado/abonos'),
      headers: _headers,
      body: jsonEncode({
        'idUsuario': idUsuario,
        'idMetodoPago': idMetodoPago,
        'cantidadAbonada': cantidadAbonada,
      }),
    );

    final datos = _procesarRespuesta(respuesta);

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    throw Exception('La respuesta al registrar el abono no es válida');
  }

  // =========================
  // LIQUIDAR APARTADO
  // =========================

  static Future<Map<String, dynamic>> liquidarApartado(
    int idApartado,
  ) async {
    final respuesta = await http.put(
      Uri.parse('$baseUrl/api/apartados/$idApartado/liquidar'),
      headers: _headers,
    );

    final datos = _procesarRespuesta(respuesta);

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    return {};
  }

  // =========================
  // CANCELAR APARTADO
  // =========================

  static Future<Map<String, dynamic>> cancelarApartado(
    int idApartado,
  ) async {
    final respuesta = await http.put(
      Uri.parse('$baseUrl/api/apartados/$idApartado/cancelar'),
      headers: _headers,
    );

    final datos = _procesarRespuesta(respuesta);

    if (datos is Map) {
      return Map<String, dynamic>.from(datos);
    }

    return {};
  }
}
