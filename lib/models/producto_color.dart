
import 'package:zapcontrol/models/producto_talla.dart';

class ProductoColor {
  final String color;
  final String imagen;
  final List<ProductoTalla> tallas;
  final int? idColorProducto;
  final List<int> idsColores;

  ProductoColor({
    required this.color,
    required this.imagen,
    required this.tallas,
    this.idColorProducto,
    this.idsColores = const [],
  });

  int? get idColor {
    return idsColores.isEmpty ? null : idsColores.first;
  }

  factory ProductoColor.fromJson(Map<String, dynamic> json) {
    dynamic colorJson =
        json['color'] ??
        json['nombreColor'] ??
        json['colorNombre'] ??
        json['nombre'] ??
        '';

    final List<int> idsColores = [];

    if (colorJson is Map) {
      colorJson = colorJson['nombre'] ??
          colorJson['color'] ??
          colorJson['descripcion'] ??
          '';
    } else if (colorJson is List) {
      if (colorJson.isNotEmpty && colorJson.first is Map) {
        final primerColor =
            Map<String, dynamic>.from(colorJson.first as Map);

        colorJson = primerColor['nombre'] ??
            primerColor['color'] ??
            primerColor['descripcion'] ??
            '';
      } else {
        colorJson = '';
      }
    }

    final dynamic coloresJson = json['colores'];

    if (coloresJson is List) {
      for (final item in coloresJson) {
        if (item is Map) {
          final colorMap = Map<String, dynamic>.from(item);

          final id = _toIntNullable(
            colorMap['idColor'] ?? colorMap['id_color'],
          );

          if (id != null && !idsColores.contains(id)) {
            idsColores.add(id);
          }
        }
      }
    }

    if ((colorJson == null || colorJson.toString().isEmpty) &&
        coloresJson is List &&
        coloresJson.isNotEmpty) {
      final primerColor = coloresJson.first;

      if (primerColor is Map) {
        colorJson = primerColor['nombre'] ??
            primerColor['color'] ??
            primerColor['descripcion'] ??
            '';
      }
    }

    final idColorDirecto = _toIntNullable(
      json['idColor'] ?? json['id_color'],
    );

    if (idColorDirecto != null &&
        !idsColores.contains(idColorDirecto)) {
      idsColores.add(idColorDirecto);
    }

    final dynamic tallasJson =
        json['tallas'] ??
        json['variantes'] ??
        json['detalles'] ??
        json['productoTallas'] ??
        [];

    final List<ProductoTalla> tallas = [];

    if (tallasJson is List) {
      for (final item in tallasJson) {
        if (item is Map) {
          tallas.add(
            ProductoTalla.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    return ProductoColor(
      color: colorJson?.toString() ?? '',
      imagen: (json['imagen'] ??
              json['urlImagen'] ??
              json['foto'] ??
              json['nombreImagen'] ??
              '')
          .toString(),
      tallas: tallas,
      idColorProducto: _toIntNullable(
        json['idColorProducto'] ??
            json['id_color_producto'],
      ),
      idsColores: idsColores,
    );
  }

  int get stockTotal {
    return tallas.fold(
      0,
      (total, productoTalla) => total + productoTalla.stock,
    );
  }

  static int? _toIntNullable(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(value.toString());
  }
}
