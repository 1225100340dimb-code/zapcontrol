class ProductoTalla {
  final String talla;
  int stock;
  final String codigoBarras;
  final int? idVariante;

  ProductoTalla({
    required this.talla,
    required this.stock,
    required this.codigoBarras,
    this.idVariante,
  });
}