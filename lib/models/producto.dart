import 'package:zapcontrol/models/producto_color.dart';

class Producto {
  final int idProducto;
  final String sku;
  final String marca;
  final String modelo;
  final num precio;
  final int idCategoria;
  final String categoria;
  final String estado;
  final int stockTotal;
  final List<ProductoColor> colores;

  Producto({
    this.idProducto = 0,
    this.sku = '',
    required this.marca,
    required this.modelo,
    required this.precio,
    this.idCategoria = 0,
    this.categoria = '',
    this.estado = 'Activo',
    int? stockTotal,
    required this.colores,
  }) : stockTotal =
           stockTotal ??
           colores.fold(0, (total, color) => total + color.stockTotal);

  factory Producto.fromJson(Map<String, dynamic> json) {
    final coloresJson = json['colores'] as List<dynamic>? ?? [];

    final colores = coloresJson.map((item) {
      return ProductoColor.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    return Producto(
      idProducto: _toInt(json['idProducto']),
      sku: (json['sku'] ?? '').toString(),
      marca: (json['marca'] ?? '').toString(),
      modelo: (json['modelo'] ?? '').toString(),
      precio: _toNum(json['precio']),
      idCategoria: _toInt(json['idCategoria']),
      categoria: (json['categoria'] ?? '').toString(),
      estado: (json['estado'] ?? 'Activo').toString(),
      stockTotal: json['stockTotal'] == null
          ? null
          : _toInt(json['stockTotal']),
      colores: colores,
    );
  }

  Producto.nuevo({
    required this.marca,
    required this.modelo,
    required this.precio,
    required this.idCategoria,
    required this.colores,
    this.categoria = '',
  }) : idProducto = 0,
       sku = '',
       estado = 'Activo',
       stockTotal = colores.fold(0, (total, color) => total + color.stockTotal);

  Map<String, dynamic> toJson() {
    return {
      'marca': marca,
      'modelo': modelo,
      'precio': precio,
      'idCategoria': idCategoria,
    };
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static num _toNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '') ?? 0;
  }
}
