
class Talla {
  final int idTalla;
  final String talla;

  Talla({
    required this.idTalla,
    required this.talla,
  });

  // Recibir una talla desde Flask.
  factory Talla.fromJson(Map<String, dynamic> json) {
    return Talla(
      idTalla: json['idTalla'] as int,
      talla: json['talla'].toString(),
    );
  }

  // Preparar los datos para registrar una talla.
  Map<String, dynamic> toJson() {
    return {
      'talla': talla,
    };
  }
}
