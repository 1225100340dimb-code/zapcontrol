import 'package:flutter/material.dart';
import 'package:zapcontrol/models/apartado.dart';
import 'package:zapcontrol/services/api_service.dart';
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
  bool _cargando = true;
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

      final apartados = datos.map((json) => Apartado.fromJson(json)).toList();

      if (!mounted) return;

      setState(() {
        _apartados = apartados;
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

  List<Apartado> get _apartadosFiltrados {
    return _apartados.where((apartado) {
      final coincideEstado =
          _filtroSeleccionado == 'Todos' ||
          apartado.estado.toLowerCase() == _filtroSeleccionado.toLowerCase();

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
                        onPressed: () => _searchController.clear(),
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
                        final colorEstado = _colorEstado(apartado.estado);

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
                                          apartado.estado,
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
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Total del apartado',
                                        style: TextStyle(
                                          color: Color(0xFF60718A),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        _formatearMoneda(apartado.total),
                                        style: const TextStyle(
                                          color: Color(0xFF172B4D),
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  const Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Ver detalle',
                                        style: TextStyle(
                                          color: Color(0xFF2875FF),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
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
