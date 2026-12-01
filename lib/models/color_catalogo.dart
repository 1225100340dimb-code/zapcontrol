
class ColorCatalogo {
  final int idColor;
  final String nombre;
  final String codigoHex;

  ColorCatalogo({
    required this.idColor,
    required this.nombre,
    required this.codigoHex,
  });

  // Recibir un color desde Flask.
  factory ColorCatalogo.fromJson(Map<String, dynamic> json) {
    return ColorCatalogo(
      idColor: json['idColor'] as int,
      nombre: json['nombre'] as String,
      codigoHex: json['codigoHex'] as String,
    );
  }

  // Preparar los datos para registrar un color.
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'codigoHex': codigoHex,
    };
  }
}
