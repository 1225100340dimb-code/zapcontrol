
import 'color_catalogo.dart';
import 'variante.dart';

class ColorProducto {
  final int idColorProducto;
  final int idColor;
  final String imagen;
  final ColorCatalogo color;
  final List<Variante> variantes;

  // Constructor para presentaciones de color existentes.
  ColorProducto({
    required this.idColorProducto,
    required this.idColor,
    required this.imagen,
    required this.color,
    required this.variantes,
  });

  // Recibir una presentación de color desde Flask.
  factory ColorProducto.fromJson(Map<String, dynamic> json) {
    final datosColor = json['color'];

    if (datosColor == null) {
      throw FormatException(
        'La presentación no contiene información del color.',
      );
    }

    final colorProducto = ColorCatalogo.fromJson(
      Map<String, dynamic>.from(datosColor),
    );

    return ColorProducto(
      idColorProducto: json['idColorProducto'],
      idColor: colorProducto.idColor,
      imagen: json['imagen'],
      color: colorProducto,
      variantes: (json['tallas'] as List<dynamic>? ?? [])
          .map((item) => Variante.fromJson(item))
          .toList(),
    );
  }

  // Constructor para crear una presentación nueva.
  ColorProducto.nuevo({
    required this.color,
    required this.imagen,
    required this.variantes,
  })  : idColorProducto = 0,
        idColor = color.idColor;
}
