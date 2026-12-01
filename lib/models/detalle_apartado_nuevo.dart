import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/models/producto_color.dart';
import 'package:zapcontrol/models/producto_talla.dart';

class DetalleApartadoNuevo {
  final Producto producto;
  final ProductoColor color;
  final ProductoTalla talla;

  int cantidad;

  DetalleApartadoNuevo({
    required this.producto,
    required this.color,
    required this.talla,
    required this.cantidad,
  });

  // Importe del producto según su precio y cantidad.
  double get importe => (producto.precio * cantidad).toDouble();

  // Identificador real de la variante en SQL Server.
  int get idVariante => talla.idVariante ?? 0;

  // Preparar información para enviar al backend.
  Map<String, dynamic> toJson() {
    final id = talla.idVariante;

    if (id == null || id <= 0) {
      throw Exception(
        'No se puede registrar el producto: falta un idVariante válido.',
      );
    }

    if (cantidad <= 0) {
      throw Exception('La cantidad del producto debe ser mayor que cero.');
    }

    return {'idVariante': id, 'cantidad': cantidad};
  }
}
