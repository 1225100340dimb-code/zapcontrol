
import 'package:flutter/material.dart';
import 'package:zapcontrol/core/style_colors.dart';
import 'package:zapcontrol/data/productos_data.dart';
import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/models/producto_color.dart';
import 'package:zapcontrol/models/producto_talla.dart';
import 'package:zapcontrol/screens/detalle_producto_apartado_screen.dart';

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

  final List<String> _categorias = [
    'Todos',
    'Deportivo',
    'Casual',
    'Escolar',
  ];

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productosExpandidos = productos.expand((producto) {
      return producto.colores.map((color) {
        return {
          'producto': producto,
          'color': color,
        };
      });
    });

    final productosFiltrados = productosExpandidos.where((item) {
      final producto = item['producto'] as Producto;
      final color = item['color'] as ProductoColor;

      final coincideBusqueda =
          '${producto.marca} ${producto.modelo} ${producto.sku} ${color.color}'
              .toLowerCase()
              .contains(_busqueda.toLowerCase());

      final coincideCategoria =
          _categoriaSeleccionada == 'Todos' ||
              producto.categoria == _categoriaSeleccionada;

      return coincideBusqueda && coincideCategoria;
    }).toList();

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
                        foregroundColor:
                            seleccionado ? Colors.white : Colors.black87,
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
              child: productosFiltrados.isEmpty
                  ? const Center(
                      child: Text('No se encontraron productos'),
                    )
                  : ListView.builder(
                      itemCount: productosFiltrados.length,
                      itemBuilder: (context, index) {
                        final item = productosFiltrados[index];

                        final producto =
                            item['producto'] as Producto;
                        final color =
                            item['color'] as ProductoColor;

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
                            contentPadding:
                                const EdgeInsets.all(10),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 65,
                                height: 65,
                                color: StyleColors.fondo,
                                child: Image.asset(
                                  'assets/images/${color.imagen}',
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) =>
                                      const Icon(Icons.image_not_supported),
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
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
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
                                  builder: (_) =>
                                      DetalleProductoApartadoScreen(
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
            ),
          ],
        ),
      ),
    );
  }
}
