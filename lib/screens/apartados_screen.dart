
import 'package:flutter/material.dart';
import 'package:zapcontrol/models/apartado.dart';
import 'package:zapcontrol/services/api_service.dart';
import 'package:zapcontrol/services/servicio_auth.dart';
import 'package:zapcontrol/screens/nuevo_apartado_screen.dart';
import 'package:zapcontrol/screens/detalle_apartado_screen.dart';
import 'package:zapcontrol/data/carrito_apartado_data.dart';

class ApartadosScreen extends StatefulWidget {
  const ApartadosScreen({super.key});

  @override
  State<ApartadosScreen> createState() => _ApartadosScreenState();
}

class _ApartadosScreenState extends State<ApartadosScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Apartado> _apartados = [];
  final Map<int, Map<String, dynamic>> _datosExtra = {};

  bool _cargando = true;
  bool _cancelando = false;

  String? _error;
  String _filtroSeleccionado = 'Todos';
  String _textoBusqueda = '';

  final List<String> _filtros = [
    'Todos',
    'Activo',
    'Liquidado',
    'Cancelado',
    'Vencido',
  ];

  bool get _esAdministrador {
    final rol = ServicioAuth.usuarioActual?.rol.trim().toLowerCase();
    return rol == 'administrador' || rol == 'admin';
  }

  @override
  void initState() {
    super.initState();

    _cargarApartados();

    _searchController.addListener(() {
      setState(() {
        _textoBusqueda = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _cargarApartados() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final datos = await ApiService.obtenerApartados();

      final apartados = <Apartado>[];
      final extras = <int, Map<String, dynamic>>{};

      for (final elemento in datos) {
        final json = Map<String, dynamic>.from(elemento);

        final apartado = Apartado.fromJson(json);

        apartados.add(apartado);

        extras[apartado.idApartado] = json;
      }

      if (!mounted) return;

      setState(() {
        _apartados = apartados;

        _datosExtra
          ..clear()
          ..addAll(extras);

        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  Future<void> _abrirNuevoApartado() async {
    CarritoApartadoData.limpiar();

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NuevoApartadoScreen()),
    );

    if (mounted) {
      _cargarApartados();
    }
  }

  Future<void> _abrirDetalle(Apartado apartado) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            DetalleApartadoScreen(idApartado: apartado.idApartado),
      ),
    );

    if (mounted) {
      _cargarApartados();
    }
  }

  double _numero(dynamic valor) {
    if (valor == null) return 0;

    if (valor is num) {
      return valor.toDouble();
    }

    return double.tryParse(valor.toString()) ?? 0;
  }

  double _totalAbonado(Apartado apartado) {
    final datos = _datosExtra[apartado.idApartado];

    return _numero(datos?['totalAbonado']);
  }

  double _restante(Apartado apartado) {
    final datos = _datosExtra[apartado.idApartado];

    final valor = datos?['saldoPendiente'] ?? datos?['restante'];

    if (valor != null) {
      return _numero(valor);
    }

    final resultado = apartado.total - _totalAbonado(apartado);

    return resultado < 0 ? 0 : resultado;
  }

  String _usuarioCancelacion(Apartado apartado) {
    final datos = _datosExtra[apartado.idApartado];

    return datos?['usuarioCancelacion']?.toString() ?? '';
  }

  String _fechaCancelacion(Apartado apartado) {
    final datos = _datosExtra[apartado.idApartado];

    final valor = datos?['fechaCancelacion'];

    if (valor == null || valor.toString().isEmpty) {
      return '';
    }

    final fecha = DateTime.tryParse(valor.toString());

    if (fecha == null) {
      return valor.toString();
    }

    return _formatearFecha(fecha);
  }

  String _estadoMostrar(Apartado apartado) {
    final estado = apartado.estado;

    if (estado.toLowerCase() == 'activo' &&
        DateTime.now().isAfter(apartado.fechaFin) &&
        _restante(apartado) > 0) {
      return 'Vencido';
    }

    return estado;
  }

  List<Apartado> get _apartadosFiltrados {
    return _apartados.where((apartado) {
      final estado = _estadoMostrar(apartado);

      final coincideEstado =
          _filtroSeleccionado == 'Todos' ||
          estado.toLowerCase() == _filtroSeleccionado.toLowerCase();

      final coincideBusqueda =
          apartado.nombreCliente.toLowerCase().contains(_textoBusqueda) ||
          apartado.usuario.toLowerCase().contains(_textoBusqueda) ||
          apartado.idApartado.toString().contains(_textoBusqueda);

      return coincideEstado && coincideBusqueda;
    }).toList();
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}/'
        '${fecha.year}';
  }

  String _formatearMoneda(double cantidad) {
    return '\$${cantidad.toStringAsFixed(2)}';
  }

  Color _colorEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'activo':
        return const Color(0xFF2875FF);
      case 'liquidado':
        return const Color(0xFF159B62);
      case 'cancelado':
        return const Color(0xFFE05252);
      case 'vencido':
        return const Color(0xFFE59A20);
      default:
        return const Color(0xFF60718A);
    }
  }

  Future<void> _confirmarCancelacion(Apartado apartado) async {
    if (!_esAdministrador) return;

    if (apartado.estado.trim().toLowerCase() != 'activo') {
      _mostrarMensaje(
        'Solamente se pueden cancelar apartados activos.',
        esError: true,
      );
      return;
    }

    if (_totalAbonado(apartado) > 0) {
      _mostrarMensaje(
        'No se puede cancelar un apartado que ya tiene abonos.',
        esError: true,
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancelar apartado'),
          content: Text(
            '¿Estás seguro de cancelar el apartado '
            '#${apartado.idApartado} de '
            '${apartado.nombreCliente}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('No, regresar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE05252),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Sí, cancelar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    await _cancelarApartado(apartado);
  }

  Future<void> _cancelarApartado(Apartado apartado) async {
    final usuario = ServicioAuth.usuarioActual;

    if (usuario == null) {
      _mostrarMensaje(
        'No se encontró el usuario que inició sesión.',
        esError: true,
      );
      return;
    }

    final int? idUsuario = usuario.idUsuario;

    if (idUsuario == null || idUsuario <= 0) {
      _mostrarMensaje(
        'El identificador del usuario no es válido.',
        esError: true,
      );
      return;
    }

    setState(() {
      _cancelando = true;
    });

    try {
      await ApiService.cancelarApartado(
        idApartado: apartado.idApartado,
        idUsuario: idUsuario,
      );

      if (!mounted) return;

      _mostrarMensaje('Apartado cancelado correctamente.');

      await _cargarApartados();
    } catch (e) {
      if (mounted) {
        _mostrarMensaje(
          e.toString().replaceFirst('Exception: ', ''),
          esError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _cancelando = false;
        });
      }
    }
  }

  void _mostrarMensaje(String mensaje, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: esError
            ? const Color(0xFFE05252)
            : const Color(0xFF159B62),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final apartados = _apartadosFiltrados;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Apartados',
          style: TextStyle(
            color: Color(0xFF172B4D),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF172B4D)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirNuevoApartado,
        backgroundColor: const Color(0xFF2875FF),
        foregroundColor: Colors.white,
        tooltip: 'Registrar apartado',
        child: const Icon(Icons.add, size: 30),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar cliente, usuario o folio...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF8290A5)),
                suffixIcon: _textoBusqueda.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFDCE5F2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFDCE5F2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFF2875FF)),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _filtros.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filtro = _filtros[index];

                final seleccionado = _filtroSeleccionado == filtro;

                return ChoiceChip(
                  label: Text(filtro),
                  selected: seleccionado,
                  onSelected: (_) {
                    setState(() {
                      _filtroSeleccionado = filtro;
                    });
                  },
                  selectedColor: const Color(0xFF2875FF),
                  backgroundColor: const Color(0xFFEDF2F8),
                  labelStyle: TextStyle(
                    color: seleccionado
                        ? Colors.white
                        : const Color(0xFF60718A),
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide.none,
                  showCheckmark: false,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Row(
              children: [
                Text(
                  '${apartados.length} apartados encontrados',
                  style: const TextStyle(
                    color: Color(0xFF60718A),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _cargarApartados,
                  icon: const Icon(Icons.refresh, color: Color(0xFF2875FF)),
                  tooltip: 'Actualizar',
                ),
              ],
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 45,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No se pudieron cargar los apartados',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _cargarApartados,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  )
                : apartados.isEmpty
                ? const Center(
                    child: Text(
                      'No hay apartados para mostrar',
                      style: TextStyle(color: Color(0xFF60718A)),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _cargarApartados,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                      itemCount: apartados.length,
                      itemBuilder: (context, index) {
                        final apartado = apartados[index];

                        final estado = _estadoMostrar(apartado);

                        final colorEstado = _colorEstado(estado);

                        final abonado = _totalAbonado(apartado);

                        final restante = _restante(apartado);


                        final puedeCancelar =
                            _esAdministrador &&
                            apartado.estado.trim().toLowerCase() == 'activo' &&
                            abonado <= 0;

                        final canceladoPor = _usuarioCancelacion(apartado);

                        final fechaCancelacion = _fechaCancelacion(apartado);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          color: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: Color(0xFFDCE5F2)),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _abrirDetalle(apartado),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEDF2F8),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.bookmark_outline,
                                          color: Color(0xFF243955),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              apartado.nombreCliente,
                                              style: const TextStyle(
                                                color: Color(0xFF172B4D),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              'Apartado #${apartado.idApartado}',
                                              style: const TextStyle(
                                                color: Color(0xFF60718A),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colorEstado.withValues(
                                            alpha: 0.12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          estado,
                                          style: TextStyle(
                                            color: colorEstado,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 22),
                                  _dato(
                                    'Fecha de inicio',
                                    _formatearFecha(apartado.fechaInicio),
                                  ),
                                  const SizedBox(height: 7),
                                  _dato(
                                    'Fecha de vencimiento',
                                    _formatearFecha(apartado.fechaFin),
                                  ),
                                  const SizedBox(height: 7),
                                  _dato(
                                    'Duración',
                                    '${apartado.diasApartado} días',
                                  ),
                                  const SizedBox(height: 7),
                                  _dato('Registrado por', apartado.usuario),
                                  const Divider(height: 22),
                                  _filaDinero(
                                    'Total del apartado',
                                    apartado.total,
                                    destacado: true,
                                  ),
                                  const SizedBox(height: 9),
                                  _filaDinero(
                                    'Total abonado',
                                    abonado,
                                    color: const Color(0xFF159B62),
                                  ),
                                  const SizedBox(height: 9),
                                  _filaDinero(
                                    'Restante',
                                    restante,
                                    color: restante > 0
                                        ? const Color(0xFFE59A20)
                                        : const Color(0xFF159B62),
                                  ),
                                  if (estado.toLowerCase() == 'cancelado') ...[
                                    const Divider(height: 22),
                                    if (canceladoPor.isNotEmpty)
                                      _dato('Cancelado por', canceladoPor),
                                    if (fechaCancelacion.isNotEmpty) ...[
                                      const SizedBox(height: 7),
                                      _dato(
                                        'Fecha de cancelación',
                                        fechaCancelacion,
                                      ),
                                    ],
                                  ],
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      if (puedeCancelar)
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: _cancelando
                                                ? null
                                                : () {
                                                    _confirmarCancelacion(
                                                      apartado,
                                                    );
                                                  },
                                            icon: const Icon(
                                              Icons.cancel_outlined,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'Cancelar apartado',
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: const Color(
                                                0xFFE05252,
                                              ),
                                              side: const BorderSide(
                                                color: Color(0xFFE05252),
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (puedeCancelar)
                                        const SizedBox(width: 10),
                                      const Text(
                                        'Ver detalle',
                                        style: TextStyle(
                                          color: Color(0xFF2875FF),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.arrow_forward_ios,
                                        size: 12,
                                        color: Color(0xFF2875FF),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filaDinero(
    String titulo,
    double cantidad, {
    Color? color,
    bool destacado = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          titulo,
          style: TextStyle(
            color: destacado
                ? const Color(0xFF60718A)
                : const Color(0xFF8290A5),
            fontWeight: destacado ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
        Text(
          _formatearMoneda(cantidad),
          style: TextStyle(
            color: color ?? const Color(0xFF172B4D),
            fontSize: destacado ? 17 : 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _dato(String titulo, String valor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 145,
          child: Text(
            titulo,
            style: const TextStyle(color: Color(0xFF60718A), fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            valor,
            style: const TextStyle(
              color: Color(0xFF243955),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
