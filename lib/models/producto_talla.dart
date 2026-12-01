
class ProductoTalla {
  final String talla;
  int stock;
  final String codigoBarras;
  final int? idVariante;
  final int? idTalla;

  ProductoTalla({
    required this.talla,
    required this.stock,
    required this.codigoBarras,
    this.idVariante,
    this.idTalla,
  });

  factory ProductoTalla.fromJson(Map<String, dynamic> json) {
    return ProductoTalla(
      talla: (json['talla'] ??
              json['nombreTalla'] ??
              json['descripcionTalla'] ??
              '')
          .toString(),
      stock: _toInt(
        json['stock'] ??
            json['existencias'] ??
            json['cantidadDisponible'],
      ),
      codigoBarras: (json['codigoBarras'] ??
              json['codigo_barras'] ??
              json['codigo'] ??
              '')
          .toString(),
      idVariante: _toIntNullable(
        json['idVariante'] ?? json['id_variante'],
      ),
      idTalla: _toIntNullable(
        json['idTalla'] ?? json['id_talla'],
      ),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _toIntNullable(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(value.toString());
  }
}
