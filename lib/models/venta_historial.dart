
class VentaHistorial {
  final int idVenta;
  final String folio;
  final String estado;
  final DateTime fecha;
  final double subtotal;
  final double iva;
  final double total;
  final String origen;
  final String vendedor;

  const VentaHistorial({
    required this.idVenta,
    required this.folio,
    required this.estado,
    required this.fecha,
    required this.subtotal,
    required this.iva,
    required this.total,
    required this.origen,
    required this.vendedor,
  });

  factory VentaHistorial.fromJson(Map<String, dynamic> json) {
    return VentaHistorial(
      idVenta: (json['idVenta'] as num).toInt(),
      folio: json['folio']?.toString() ?? '',
      estado: json['estado']?.toString() ?? '',
      fecha: DateTime.parse(json['fecha'].toString()),
      subtotal: (json['subtotal'] as num).toDouble(),
      iva: (json['iva'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      origen: json['origen']?.toString() ?? '',
      vendedor: json['vendedor']?.toString() ?? '',
    );
  }
}

