import 'package:flutter/material.dart';
import 'package:zapcontrol/core/style_colors.dart';
import 'package:zapcontrol/data/carrito_data.dart';
import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/models/producto_color.dart';
import 'package:zapcontrol/screens/pantalla_nuevo_producto.dart';
import 'package:zapcontrol/screens/venta_screen.dart';
import 'package:zapcontrol/services/api.dart';
import 'package:zapcontrol/services/servicio_auth.dart';
import 'package:zapcontrol/widgets/producto_card.dart';

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  late Future<List<Producto>> _productosFuture;

  @override
  void initState() {
    super.initState();
    _productosFuture = Api.obtenerProductosCompletos();
  }

  void _recargarProductos() {
    setState(() {
      _productosFuture = Api.obtenerProductosCompletos();
    });
  }

  final bool esAdministrador =
      ServicioAuth.usuarioActual?.rol == "Administrador";

  final bool esGerente = ServicioAuth.usuarioActual?.rol == "Gerente";

  String _categoriaSeleccionada = "Todos";

  final List<String> _categorias = ["Todos", "Deportivo", "Casual", "Escolar"];

  String _busqueda = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(80),
              child: Image.asset(
                'assets/images/logo.png',
                width: 50,
                height: 50,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Productos'),
          ],
        ),
        titleTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
          color: Colors.black,
          fontSize: 22,
        ),
        actions: [
          if (esAdministrador || esGerente)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PantallaNuevoProducto(),
                  ),
                ).then((_) {
                  _recargarProductos();
                });
              },
            ),
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => VentaScreen()),
                  );
                },
                icon: const Icon(Icons.shopping_cart_outlined),
                iconSize: 35,
              ),
              Positioned(
                bottom: 30,
                left: 23,
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    color: Colors.red.shade400,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      "${CarritoData.carrito.length}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Buscador.
            TextField(
              decoration: InputDecoration(
                filled: true,
                fillColor: StyleColors.fondo,
                prefixIcon: const Icon(Icons.search),
                hintText: "Buscar producto...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (valor) {
                setState(() {
                  _busqueda = valor;
                });
              },
            ),

            const SizedBox(height: 16),

            // Categorías horizontales.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categorias.map((cat) {
                  final bool esSeleccionado = _categoriaSeleccionada == cat;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _categoriaSeleccionada = cat;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: esSeleccionado
                            ? StyleColors.resaltado
                            : StyleColors.fondo,
                        foregroundColor: esSeleccionado
                            ? Colors.white
                            : Colors.black87,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(cat),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: FutureBuilder<List<Producto>>(
                future: _productosFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 40,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            snapshot.error.toString().replaceFirst(
                              'Exception: ',
                              '',
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _recargarProductos,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    );
                  }

                  final productos = snapshot.data ?? [];

                  // Expandimos cada producto por sus colores.
                  final productosExpandidos = productos.expand((producto) {
                    return producto.colores.map((colorObj) {
                      return {'producto': producto, 'colorObj': colorObj};
                    });
                  }).toList();

                  // Filtros de búsqueda y categoría.
                  final productosFiltrados = productosExpandidos.where((item) {
                    final producto = item['producto'] as Producto;

                    final coincideNombre =
                        ('${producto.marca} ${producto.modelo}')
                            .toLowerCase()
                            .contains(_busqueda.toLowerCase());

                    final coincideCategoria =
                        _categoriaSeleccionada == 'Todos' ||
                        producto.categoria == _categoriaSeleccionada;

                    return coincideNombre && coincideCategoria;
                  }).toList();

                  if (productosFiltrados.isEmpty) {
                    return const Center(
                      child: Text('No se encontraron productos'),
                    );
                  }

                  return ListView.builder(
                    itemCount: productosFiltrados.length,
                    itemBuilder: (context, index) {
                      final item = productosFiltrados[index];

                      final producto = item['producto'] as Producto;

                      final colorObj = item['colorObj'] as ProductoColor;

                      return ProductoCard(
                        producto: producto,
                        colorProducto: colorObj,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
