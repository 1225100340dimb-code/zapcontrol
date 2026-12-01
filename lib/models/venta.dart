import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/models/producto_color.dart';

class Venta {
  final Producto producto;
  final ProductoColor color;

  int cantidad;
  final String talla;
  final int idVariante;
  final int stockDisponible;

  Venta({
    required this.producto,
    required this.color,
    required this.cantidad,
    required this.talla,
    this.idVariante = 0,
    this.stockDisponible = 0,
  });
}
