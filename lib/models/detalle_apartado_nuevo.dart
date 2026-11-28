
import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/models/producto_color.dart';
import 'package:zapcontrol/models/producto_talla.dart';

class DetalleApartadoNuevo {
  final Producto producto;
  final ProductoColor color;
  final ProductoTalla talla;

  int cantidad;

  // Se asignará cuando tengamos el idVariante real de la API.
  final int? idVariante;

  DetalleApartadoNuevo({
    required this.producto,
    required this.color,
    required this.talla,
    required this.cantidad,
    this.idVariante,
  });

  double get importe => producto.precio * cantidad;

  Map<String, dynamic> toJson() {
    if (idVariante == null) {
      throw Exception(
        'No se puede registrar el producto: falta su idVariante real.',
      );
    }

    return {
      'idVariante': idVariante,
      'cantidad': cantidad,
    };
  }
}
