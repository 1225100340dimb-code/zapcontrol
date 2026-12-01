import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:zapcontrol/models/categoria.dart';
import 'package:zapcontrol/models/color_catalogo.dart';
import 'package:zapcontrol/models/color_producto.dart';
import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/models/talla.dart';
import 'package:zapcontrol/models/variante.dart';

class ResultadoVariante {
  final int idVariante;
  final String codigoBarras;

  ResultadoVariante({required this.idVariante, required this.codigoBarras});
}

class Api {
  static const String baseUrl = 'http://10.201.237.146:5000/api';

  // Obtener todas las categorías
  static Future<List<Categoria>> obtenerCategorias() async {
    final url = Uri.parse('$baseUrl/categorias');

    final respuesta = await http.get(url);

    if (respuesta.statusCode == 200) {
      final List<dynamic> datos = jsonDecode(respuesta.body);
      return datos.map((json) => Categoria.fromJson(json)).toList();
    } else {
      throw Exception('Error al consultar las categorías');
    }
  }

  // Registrar una categoría
  static Future<void> registrarCategoria(Categoria categoria) async {
    final url = Uri.parse('$baseUrl/categorias');

    final respuesta = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(categoria.toJson()),
    );

    if (respuesta.statusCode != 201) {
      throw Exception('No fue posible registrar la categoría');
    }
  }

  // Consultar productos generales con filtros
  static Future<List<Producto>> obtenerProductos({
    String? estado,
    String? disponibilidad,
  }) async {
    final parametros = <String, String>{};

    if (estado != null) {
      parametros['estado'] = estado;
    }

    if (disponibilidad != null) {
      parametros['disponibilidad'] = disponibilidad;
    }

    final url = Uri.parse('$baseUrl/productos')
        .replace(queryParameters: parametros.isEmpty ? null : parametros);

    final respuesta = await http.get(url);

    if (respuesta.statusCode == 200) {
      final List<dynamic> datos = jsonDecode(respuesta.body);

      return datos.map((json) => Producto.fromJson(json)).toList();
    } else {
      throw Exception('Error al consultar los productos');
    }
  }

  // Consultar todos los productos con colores y variantes
  static Future<List<Producto>> obtenerProductosCompletos() async {
    final url = Uri.parse('$baseUrl/productos/completos');

    final respuesta = await http.get(url);

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 200) {
      final List<dynamic> productos = datos;

      return productos.map((json) => Producto.fromJson(json)).toList();
    } else {
      final mensaje = datos is Map
          ? datos['error'] ?? 'Error al consultar los productos'
          : 'Error al consultar los productos';

      throw Exception(mensaje);
    }
  }

  // Registrar los datos generales de un producto
  static Future<int> registrarProducto(Producto producto) async {
    final url = Uri.parse('$baseUrl/productos');

    final respuesta = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(producto.toJson()),
    );

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 201) {
      return datos['idProducto'];
    } else {
      final mensaje = datos is Map
          ? datos['error'] ?? 'Error al registrar el producto'
          : 'Error al registrar el producto';

      throw Exception(mensaje);
    }
  }

  // Registrar una presentación de colores con su imagen
  static Future<int> agregarColorProducto({
    required int idProducto,
    required ColorProducto colorProducto,
  }) async {
    final uri = Uri.parse('$baseUrl/productos/$idProducto/colores');

    // Obtener la extensión del archivo
    final extension = path.extension(colorProducto.imagen).toLowerCase();

    // Determinar el tipo MIME
    final http.MediaType tipoMime;

    switch (extension) {
      case '.png':
        tipoMime = http.MediaType('image', 'png');
        break;

      case '.jpg':
      case '.jpeg':
        tipoMime = http.MediaType('image', 'jpeg');
        break;

      case '.webp':
        tipoMime = http.MediaType('image', 'webp');
        break;

      default:
        throw Exception('Formato de imagen no compatible');
    }

    // Crear solicitud multipart
    final solicitud = http.MultipartRequest('POST', uri);

    // Enviar el identificador del color
    solicitud.fields['idColor'] = colorProducto.idColor.toString();

    // Adjuntar la imagen con su tipo MIME
    solicitud.files.add(
      await http.MultipartFile.fromPath(
        'imagen',
        colorProducto.imagen,
        contentType: tipoMime,
      ),
    );

    // Enviar solicitud
    final respuesta = await solicitud.send();

    // Leer respuesta del servidor
    final cuerpo = await respuesta.stream.bytesToString();
    final datos = jsonDecode(cuerpo);

    if (respuesta.statusCode == 201) {
      return datos['idColorProducto'];
    }

    throw Exception(datos['error'] ?? 'No se pudo registrar la presentación');
  }

  // Registrar una variante de producto
  static Future<ResultadoVariante> agregarVariante({
    required int idColorProducto,
    required Variante variante,
  }) async {
    final respuesta = await http.post(
      Uri.parse('$baseUrl/colores-producto/$idColorProducto/variantes'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(variante.toJson()),
    );

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 201) {
      return ResultadoVariante(
        idVariante: datos['idVariante'],
        codigoBarras: datos['codigoBarras'],
      );
    }

    throw Exception(datos['error'] ?? 'No se pudo registrar la variante');
  }

  // Consultar colores
  static Future<List<ColorCatalogo>> obtenerColores() async {
    final url = Uri.parse('$baseUrl/colores');

    final respuesta = await http.get(url);

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 200) {
      return (datos as List)
          .map((json) => ColorCatalogo.fromJson(json))
          .toList();
    } else {
      final mensaje = datos is Map
          ? datos['error'] ?? 'Error al consultar los colores'
          : 'Error al consultar los colores';

      throw Exception(mensaje);
    }
  }

  // Registrar un color
  static Future<ColorCatalogo> registrarColor({
    required String nombre,
    required String codigoHex,
  }) async {
    final respuesta = await http.post(
      Uri.parse('$baseUrl/colores'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'nombre': nombre, 'codigoHex': codigoHex}),
    );

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 201) {
      return ColorCatalogo(
        idColor: datos['idColor'],
        nombre: nombre,
        codigoHex: codigoHex,
      );
    }

    throw Exception(
      datos['error'] ?? datos['mensaje'] ?? 'No se pudo registrar el color',
    );
  }

  // Consultar tallas
  static Future<List<Talla>> obtenerTallas() async {
    final url = Uri.parse('$baseUrl/tallas');

    final respuesta = await http.get(url);

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 200) {
      return (datos as List).map((json) => Talla.fromJson(json)).toList();
    } else {
      final mensaje = datos is Map
          ? datos['error'] ?? 'Error al consultar las tallas'
          : 'Error al consultar las tallas';

      throw Exception(mensaje);
    }
  }

  // Registrar una talla
  static Future<Talla> registrarTalla({required String talla}) async {
    final respuesta = await http.post(
      Uri.parse('$baseUrl/tallas'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'talla': talla}),
    );

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 201) {
      return Talla(idTalla: datos['idTalla'], talla: talla);
    }

    throw Exception(
      datos['error'] ?? datos['mensaje'] ?? 'No se pudo registrar la talla',
    );
  }
}
