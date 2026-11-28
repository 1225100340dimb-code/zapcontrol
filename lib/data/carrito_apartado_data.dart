
import 'package:zapcontrol/models/detalle_apartado_nuevo.dart';

class CarritoApartadoData {
  static final List<DetalleApartadoNuevo> carrito = [];

  static double get subtotal {
    return carrito.fold(
      0.0,
      (total, producto) => total + producto.importe,
    );
  }

  static int get totalProductos {
    return carrito.fold(
      0,
      (total, producto) => total + producto.cantidad,
    );
  }

  static void agregar(DetalleApartadoNuevo nuevo) {
    final indice = carrito.indexWhere(
      (item) =>
          item.idVariante != null &&
          item.idVariante == nuevo.idVariante,
    );

    if (indice >= 0) {
      carrito[indice].cantidad += nuevo.cantidad;
    } else {
      carrito.add(nuevo);
    }
  }

  static void eliminar(int indice) {
    if (indice >= 0 && indice < carrito.length) {
      carrito.removeAt(indice);
    }
  }

  static void limpiar() {
    carrito.clear();
  }
}
