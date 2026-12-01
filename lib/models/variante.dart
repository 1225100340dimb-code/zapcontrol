
class Variante {
  final int idVariante;
  final int idTalla;
  final String talla;
  final int stock;
  final String codigoBarras;

  Variante({
    required this.idVariante,
    required this.idTalla,
    required this.talla,
    required this.stock,
    required this.codigoBarras,
  });

  // Recibir una variante desde Flask.
  factory Variante.fromJson(Map<String, dynamic> json) {
    return Variante(
      idVariante: json['idVariante'] as int,
      idTalla: json['idTalla'] as int,
      talla: json['talla'].toString(),
      stock: json['stock'] as int,
      codigoBarras: json['codigoBarras'] as String,
    );
  }

  // Crear una variante temporal antes de guardar el producto.
  Variante.nueva({
    required this.idTalla,
    required this.talla,
    required this.stock,
  })  : idVariante = 0,
        codigoBarras = '';

  // Datos que necesita Flask para registrar la variante.
  Map<String, dynamic> toJson() {
    return {
      'idTalla': idTalla,
      'stock': stock,
    };
  }
}
