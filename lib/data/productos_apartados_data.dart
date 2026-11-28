
import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/models/producto_color.dart';
import 'package:zapcontrol/models/producto_talla.dart';

final List<Producto> productosApartados = [
  Producto(
    idProducto: 1,
    marca: 'Marca de prueba',
    modelo: 'Tenis deportivo negro',
    sku: 'ZAP001',
    precio: 450.00,
    categoria: '',
    colores: [
      ProductoColor(
        color: 'Negro',
        imagen: '',
        tallas: [
          ProductoTalla(
            talla: '26',
            stock: 2,
            codigoBarras: '',
            idVariante: 1,
          ),
          ProductoTalla(
            talla: '27',
            stock: 1,
            codigoBarras: '',
            idVariante: 2,
          ),
        ],
      ),
    ],
  ),
];
