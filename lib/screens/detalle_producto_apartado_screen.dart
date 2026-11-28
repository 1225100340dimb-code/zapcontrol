
import 'package:flutter/material.dart';
import 'package:zapcontrol/core/style_colors.dart';
import 'package:zapcontrol/data/carrito_apartado_data.dart';
import 'package:zapcontrol/models/detalle_apartado_nuevo.dart';
import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/models/producto_color.dart';
import 'package:zapcontrol/models/producto_talla.dart';

class DetalleProductoApartadoScreen extends StatefulWidget {
  final Producto producto;
  final ProductoColor productoColor;

  const DetalleProductoApartadoScreen({
    super.key,
    required this.producto,
    required this.productoColor,
  });

  @override
  State<DetalleProductoApartadoScreen> createState() =>
      _DetalleProductoApartadoScreenState();
}

class _DetalleProductoApartadoScreenState
    extends State<DetalleProductoApartadoScreen> {
  late ProductoColor colorSeleccionado;
  late String tallaSeleccionada;

  int cantidad = 1;

  @override
  void initState() {
    super.initState();

    colorSeleccionado = widget.productoColor;

    tallaSeleccionada = colorSeleccionado.tallas.isNotEmpty
        ? colorSeleccionado.tallas.first.talla
        : '';
  }

  ProductoTalla? get tallaActual {
    for (final talla in colorSeleccionado.tallas) {
      if (talla.talla == tallaSeleccionada) {
        return talla;
      }
    }

    return null;
  }

  void _agregarApartado() {
    final talla = tallaActual;

    if (talla == null || talla.stock <= 0) {
      return;
    }

    if (cantidad > talla.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La cantidad supera las existencias disponibles',
          ),
        ),
      );
      return;
    }

    CarritoApartadoData.agregar(
      DetalleApartadoNuevo(
        producto: widget.producto,
        color: colorSeleccionado,
        talla: talla,
        cantidad: cantidad,
        idVariante: talla.idVariante,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Producto agregado al apartado'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final talla = tallaActual;
    final stock = talla?.stock ?? 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Seleccionar producto',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 190,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
              ),
              child: Center(
                child: Image.asset(
                  'assets/images/${colorSeleccionado.imagen}',
                  errorBuilder: (_, _, _) =>
                      const Icon(
                    Icons.image_not_supported,
                    size: 50,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            Text(
              '${widget.producto.marca} ${widget.producto.modelo}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'SKU: ${widget.producto.sku}',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              '\$${widget.producto.precio.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Selecciona un color',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.producto.colores.map((color) {
                final seleccionado = color == colorSeleccionado;

                return ChoiceChip(
                  label: Text(color.color),
                  selected: seleccionado,
                  selectedColor: Colors.blue.shade100,
                  onSelected: (_) {
                    setState(() {
                      colorSeleccionado = color;
                      tallaSeleccionada = color.tallas.isNotEmpty
                          ? color.tallas.first.talla
                          : '';
                      cantidad = 1;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            const Text(
              'Selecciona una talla',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 10),

            if (colorSeleccionado.tallas.isEmpty)
              const Text(
                'No hay tallas registradas para este color',
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: colorSeleccionado.tallas.map((tallaObj) {
                  final seleccionado =
                      tallaObj.talla == tallaSeleccionada;

                  return ChoiceChip(
                    label: Text(
                      '${tallaObj.talla} (${tallaObj.stock})',
                    ),
                    selected: seleccionado,
                    selectedColor: Colors.blue.shade100,
                    onSelected: (_) {
                      setState(() {
                        tallaSeleccionada = tallaObj.talla;
                        cantidad = 1;
                      });
                    },
                  );
                }).toList(),
              ),

            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
              ),
              child: Column(
                children: [
                  _filaDetalle(
                    'Color',
                    colorSeleccionado.color,
                  ),
                  const Divider(height: 22),
                  _filaDetalle(
                    'Talla',
                    tallaSeleccionada,
                  ),
                  const Divider(height: 22),
                  _filaDetalle(
                    'Existencias disponibles',
                    '$stock piezas',
                  ),
                  const Divider(height: 22),
                  _filaDetalle(
                    'Importe',
                    '\$${(widget.producto.precio * cantidad).toStringAsFixed(2)}',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Cantidad',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                IconButton.filled(
                  onPressed: cantidad > 1
                      ? () => setState(() => cantidad--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  child: Text(
                    '$cantidad',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                IconButton.filled(
                  onPressed: cantidad < stock
                      ? () => setState(() => cantidad++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: stock > 0 ? _agregarApartado : null,
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text(
                  'Agregar al apartado',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: StyleColors.resaltado,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filaDetalle(String titulo, String valor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          titulo,
          style: TextStyle(
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          valor,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
