
import 'package:flutter/material.dart';
import 'package:zapcontrol/core/style_colors.dart';
import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/models/producto_color.dart';
import 'package:zapcontrol/screens/detalle_producto_apartado_screen.dart';
import 'package:zapcontrol/services/catalogo_productos_service.dart';

class SeleccionarProductosApartadoScreen extends StatefulWidget {
  const SeleccionarProductosApartadoScreen({super.key});

  @override
  State<SeleccionarProductosApartadoScreen> createState() =>
      _SeleccionarProductosApartadoScreenState();
}

class _SeleccionarProductosApartadoScreenState
    extends State<SeleccionarProductosApartadoScreen> {
  final TextEditingController _busquedaController =
      TextEditingController();

  String _busqueda = '';
  String _categoriaSeleccionada = 'Todos';

  List<Producto> _productos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  Future<void> _cargarProductos({bool actualizar = false}) async {
    if (!mounted) return;

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final resultado =
          await CatalogoProductosService.cargarProductos(
        actualizar: actualizar,
      );

      if (!mounted) return;

      setState(() {
        _productos = resultado;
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

  List<String> get _categorias {
    final categorias = _productos
        .map((producto) => producto.categoria.trim())
        .where((categoria) => categoria.isNotEmpty)
        .toSet()
        .toList();

    categorias.sort();

    return ['Todos', ...categorias];
  }

  List<Map<String, dynamic>> get _productosFiltrados {
    final productosExpandidos = _productos
        .where(
          (producto) => producto.colores.any(
            (color) => color.tallas.any(
              (talla) =>
                  talla.idVariante != null &&
                  talla.idVariante! > 0,
            ),
          ),
        )
        .expand((producto) {
      return producto.colores
          .where(
            (color) => color.tallas.any(
              (talla) =>
                  talla.idVariante != null &&
                  talla.idVariante! > 0,
            ),
          )
          .map((color) {
        return {
          'producto': producto,
          'color': color,
        };
      });
    });

    return productosExpandidos.where((item) {
      final producto = item['producto'] as Producto;
      final color = item['color'] as ProductoColor;

      final textoBusqueda =
          '${producto.marca} ${producto.modelo} ${producto.sku} ${color.color}'
              .toLowerCase();

      final coincideBusqueda =
          textoBusqueda.contains(_busqueda.toLowerCase());

      final coincideCategoria =
          _categoriaSeleccionada == 'Todos' ||
              producto.categoria == _categoriaSeleccionada;

      return coincideBusqueda && coincideCategoria;
    }).toList();
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productos = _productosFiltrados;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Productos para apartado',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar productos',
            onPressed: _cargando
                ? null
                : () => _cargarProductos(actualizar: true),
            icon: const Icon(
              Icons.refresh,
              color: Colors.black87,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _busquedaController,
              onChanged: (valor) {
                setState(() {
                  _busqueda = valor;
                });
              },
              decoration: InputDecoration(
                filled: true,
                fillColor: StyleColors.fondo,
                prefixIcon: const Icon(Icons.search),
                hintText: 'Buscar producto...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (!_cargando && _error == null)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categorias.map((categoria) {
                    final seleccionado =
                        _categoriaSeleccionada == categoria;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _categoriaSeleccionada = categoria;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: seleccionado
                              ? StyleColors.resaltado
                              : StyleColors.fondo,
                          foregroundColor: seleccionado
                              ? Colors.white
                              : Colors.black87,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(categoria),
                      ),
                    );
                  }).toList(),
                ),
              ),

            const SizedBox(height: 16),

            Expanded(
              child: _construirContenido(productos),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirContenido(
    List<Map<String, dynamic>> productos,
  ) {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 55,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              const Text(
                'No se pudieron cargar los productos',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _cargarProductos(actualizar: true),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: StyleColors.resaltado,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_productos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 55,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              const Text(
                'No hay productos registrados',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _cargarProductos(actualizar: true),
                icon: const Icon(Icons.refresh),
                label: const Text('Actualizar'),
              ),
            ],
          ),
        ),
      );
    }

    if (productos.isEmpty) {
      return const Center(
        child: Text(
          'No se encontraron productos con variantes registradas',
          textAlign: TextAlign.center,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _cargarProductos(actualizar: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: productos.length,
        itemBuilder: (context, index) {
          final item = productos[index];

          final producto = item['producto'] as Producto;
          final color = item['color'] as ProductoColor;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: Colors.grey.shade200,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 65,
                  height: 65,
                  color: StyleColors.fondo,
                  child: Image.asset(
                    'assets/images/${color.imagen}',
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.image_not_supported,
                    ),
                  ),
                ),
              ),
              title: Text(
                '${producto.marca} ${producto.modelo}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Color: ${color.color}'),
                  Text('SKU: ${producto.sku}'),
                  Text(
                    '\$${producto.precio.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: Colors.blue,
              ),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetalleProductoApartadoScreen(
                      producto: producto,
                      productoColor: color,
                    ),
                  ),
                );

                if (mounted) {
                  setState(() {});
                }
              },
            ),
          );
        },
      ),
    );
  }
}
