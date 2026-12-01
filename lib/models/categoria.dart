class Categoria {
  final int idCategoria;
  final String clave;
  final String categoria;
  final String color;
  final String descripcion;
  final String estado;

  // Constructor normal
  Categoria({
    required this.idCategoria,
    required this.clave,
    required this.categoria,
    required this.color,
    required this.descripcion,
    required this.estado,
  });

  // Recibir datos desde Flask (GET)
  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      idCategoria: json['idCategoria'],
      clave: json['clave'],
      categoria: json['categoria'],
      color: json['color'],
      descripcion: json['descripcion'],
      estado: json['estado'],
    );
  }

  // Constructor para registrar una categoría nueva
  Categoria.nueva({
    required this.clave,
    required this.categoria,
    required this.color,
    required this.descripcion,
  }) : idCategoria = 0,
      estado = 'Activo';

  // Preparar datos para enviar a Flask (POST)
  Map<String, dynamic> toJson() {
    return {
      'clave': clave,
      'categoria': categoria,
      'color': color,
      'descripcion': descripcion,
    };
  }
}