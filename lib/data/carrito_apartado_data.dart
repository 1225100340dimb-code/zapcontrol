
import 'package:zapcontrol/models/detalle_apartado_nuevo.dart';

class CarritoApartadoData {
  static final List<DetalleApartadoNuevo> carrito = [];

  // Subtotal de todos los productos.
  static double get subtotal {
    return carrito.fold(
      0.0,
      (total, producto) => total + producto.importe,
    );
  }

  // Cantidad total de piezas.
  static int get totalProductos {
    return carrito.fold(
      0,
      (total, producto) => total + producto.cantidad,
    );
  }

  // Agregar producto al carrito.
  static void agregar(DetalleApartadoNuevo nuevo) {
    final idVarianteNuevo = nuevo.talla.idVariante;

    if (idVarianteNuevo == null || idVarianteNuevo <= 0) {
      throw Exception(
        'No se puede agregar: el producto no tiene una variante válida.',
      );
    }

    if (nuevo.cantidad <= 0) {
      throw Exception('La cantidad debe ser mayor que cero.');
    }

    final indice = carrito.indexWhere(
      (item) => item.talla.idVariante == idVarianteNuevo,
    );

    if (indice >= 0) {
      carrito[indice].cantidad += nuevo.cantidad;
    } else {
      carrito.add(nuevo);
    }
  }

  // Eliminar producto del carrito.
  static void eliminar(int indice) {
    if (indice >= 0 && indice < carrito.length) {
      carrito.removeAt(indice);
    }
  }

  // Vaciar carrito.
  static void limpiar() {
    carrito.clear();
  }

  // Obtener productos preparados para enviar a la API.
  static List<Map<String, dynamic>> obtenerProductosJson() {
    return carrito.map((producto) => producto.toJson()).toList();
  }
}
