
import 'package:flutter/material.dart';
import 'package:zapcontrol/models/venta_historial.dart';
import 'package:zapcontrol/services/api_service.dart';

class HistorialVentasScreen extends StatefulWidget {
  const HistorialVentasScreen({super.key});

  @override
  State<HistorialVentasScreen> createState() =>
      _HistorialVentasScreenState();
}

class _HistorialVentasScreenState extends State<HistorialVentasScreen> {
  int _filtroSeleccionado = 0;
  final TextEditingController _searchController = TextEditingController();

  String _textoBusqueda = '';
  List<VentaHistorial> _ventas = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _textoBusqueda = _searchController.text.toLowerCase();
      });
    });
    _cargarVentas();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _cargarVentas() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final respuesta = await ApiService.obtenerVentas();

      final ventas = respuesta
          .map((dato) => VentaHistorial.fromJson(
                Map<String, dynamic>.from(dato),
              ))
          .toList();

      if (!mounted) return;

      setState(() {
        _ventas = ventas;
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

  @override
  Widget build(BuildContext context) {
    final ventasFiltradas = _ventas.where((venta) {
      final coincideBusqueda =
          venta.folio.toLowerCase().contains(_textoBusqueda) ||
          venta.vendedor.toLowerCase().contains(_textoBusqueda);

      bool coincideFiltro = true;

      if (_filtroSeleccionado == 1) {
        coincideFiltro = venta.estado.toLowerCase() == 'finalizada';
      } else if (_filtroSeleccionado == 2) {
        coincideFiltro = venta.estado.toLowerCase() == 'en proceso';
      } else if (_filtroSeleccionado == 3) {
        coincideFiltro = venta.estado.toLowerCase() == 'cancelada';
      }

      return coincideBusqueda && coincideFiltro;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Historial de ventas',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: _cargarVentas,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por folio o vendedor...',
                hintStyle: const TextStyle(
                  color: Color(0xFF8290A5),
                  fontSize: 14,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF8290A5),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFFDCE5F2),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFFDCE5F2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                _buildFiltroBoton('Todos', 0),
                const SizedBox(width: 6),
                _buildFiltroBoton('Finalizadas', 1),
                const SizedBox(width: 6),
                _buildFiltroBoton('En proceso', 2),
                const SizedBox(width: 6),
                _buildFiltroBoton('Canceladas', 3),
              ],
            ),
            const SizedBox(height: 16),

            if (!_cargando && _error == null)
              Text(
                '${ventasFiltradas.length} ventas',
                style: const TextStyle(
                  color: Color(0xFF60718A),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),

            const SizedBox(height: 12),

            Expanded(
              child: _cargando
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 42,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No se pudieron cargar las ventas.\n$_error',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _cargarVentas,
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        )
                      : ventasFiltradas.isEmpty
                          ? const Center(
                              child: Text(
                                'No se encontraron ventas.',
                                style: TextStyle(
                                  color: Color(0xFF60718A),
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _cargarVentas,
                              child: ListView.builder(
                                itemCount: ventasFiltradas.length,
                                itemBuilder: (context, index) {
                                  return _tarjetaVenta(
                                    ventasFiltradas[index],
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltroBoton(String texto, int index) {
    final seleccionado = _filtroSeleccionado == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _filtroSeleccionado = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: seleccionado
                ? Colors.white
                : const Color(0xFFEDF2F8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: seleccionado
                  ? const Color(0xFF2875FF)
                  : Colors.transparent,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: seleccionado
                  ? const Color(0xFF2875FF)
                  : const Color(0xFF60718A),
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  Widget _tarjetaVenta(VentaHistorial venta) {
    Color colorEstado;
    Color fondoEstado;

    switch (venta.estado.toLowerCase()) {
      case 'finalizada':
        colorEstado = const Color(0xFF219653);
        fondoEstado = const Color(0xFFE3F4EA);
        break;
      case 'cancelada':
        colorEstado = Colors.red;
        fondoEstado = const Color(0xFFFDE8E8);
        break;
      default:
        colorEstado = const Color(0xFFE09B24);
        fondoEstado = const Color(0xFFFFF4DF);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFDCE5F2),
        ),
      ),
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
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: Color(0xFF243955),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        venta.folio,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF172B4D),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        venta.vendedor,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF60718A),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: fondoEstado,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    venta.estado,
                    style: TextStyle(
                      color: colorEstado,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${venta.fecha.day.toString().padLeft(2, '0')}/'
                  '${venta.fecha.month.toString().padLeft(2, '0')}/'
                  '${venta.fecha.year}',
                  style: const TextStyle(
                    color: Color(0xFF60718A),
                    fontSize: 13,
                  ),
                ),
                Text(
                  '\$${venta.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFF172B4D),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
