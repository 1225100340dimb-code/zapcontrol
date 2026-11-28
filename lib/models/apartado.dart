
class Apartado {
  final int idApartado;
  final int? idVenta;
  final String nombreCliente;
  final String estado;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final int diasApartado;
  final double total;
  final String usuario;

  const Apartado({
    required this.idApartado,
    required this.idVenta,
    required this.nombreCliente,
    required this.estado,
    required this.fechaInicio,
    required this.fechaFin,
    required this.diasApartado,
    required this.total,
    required this.usuario,
  });

  factory Apartado.fromJson(Map<String, dynamic> json) {
    return Apartado(
      idApartado: (json['idApartado'] as num).toInt(),
      idVenta: json['idVenta'] == null
          ? null
          : (json['idVenta'] as num).toInt(),
      nombreCliente: json['nombreCliente']?.toString() ?? '',
      estado: json['estado']?.toString() ?? '',
      fechaInicio: DateTime.parse(json['fechaInicio'].toString()),
      fechaFin: DateTime.parse(json['fechaFin'].toString()),
      diasApartado: (json['diasApartado'] as num).toInt(),
      total: (json['total'] as num).toDouble(),
      usuario: json['usuario']?.toString() ?? '',
    );
  }
}
