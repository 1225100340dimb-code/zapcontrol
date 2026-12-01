
import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/services/api_service.dart';

class CatalogoProductosService {
  static List<Producto> _productos = [];

  static bool _cargando = false;

  static DateTime? _ultimaActualizacion;

  static List<Producto> get productos =>
      List.unmodifiable(_productos);

  static bool get tieneProductos => _productos.isNotEmpty;

  static Future<List<Producto>> cargarProductos({
    bool actualizar = false,
  }) async {
    if (_cargando) {
      while (_cargando) {
        await Future.delayed(
          const Duration(milliseconds: 100),
        );
      }

      return productos;
    }

    if (!actualizar && _productos.isNotEmpty) {
      return productos;
    }

    _cargando = true;

    try {
      final respuesta =
          await ApiService.obtenerProductosCompletos();

      final List<Producto> nuevosProductos = [];

      for (final item in respuesta) {
        if (item is! Map) continue;

        try {
          final producto = Producto.fromJson(
            Map<String, dynamic>.from(item),
          );

          if (producto.idProducto > 0 &&
              producto.colores.isNotEmpty) {
            nuevosProductos.add(producto);
          }
        } catch (e) {
          // Se omite únicamente el producto que no se pudo interpretar.
        }
      }

      _productos = nuevosProductos;
      _ultimaActualizacion = DateTime.now();

      return productos;
    } finally {
      _cargando = false;
    }
  }

  static Future<List<Producto>> actualizarProductos() {
    return cargarProductos(actualizar: true);
  }

  static DateTime? get ultimaActualizacion =>
      _ultimaActualizacion;

  static void limpiarCatalogo() {
    _productos = [];
    _ultimaActualizacion = null;
  }
}
