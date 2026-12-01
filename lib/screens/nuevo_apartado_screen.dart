
import 'package:flutter/material.dart';
import 'package:zapcontrol/core/style_colors.dart';
import 'package:zapcontrol/data/carrito_apartado_data.dart';
import 'package:zapcontrol/screens/seleccionar_productos_apartado_screen.dart';
import 'package:zapcontrol/services/api_service.dart';
import 'package:zapcontrol/services/servicio_auth.dart';

class NuevoApartadoScreen extends StatefulWidget {
  const NuevoApartadoScreen({super.key});

  @override
  State<NuevoApartadoScreen> createState() =>
      _NuevoApartadoScreenState();
}

class _NuevoApartadoScreenState extends State<NuevoApartadoScreen> {
  final TextEditingController _clienteController =
      TextEditingController();

  int _diasApartado = 7;
  bool _guardando = false;

  @override
  void dispose() {
    _clienteController.dispose();
    super.dispose();
  }

  Future<void> _agregarProductos() async {
    if (_guardando) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const SeleccionarProductosApartadoScreen(),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  void _eliminarProducto(int index) {
    if (_guardando) return;

    setState(() {
      CarritoApartadoData.eliminar(index);
    });
  }

  Future<void> _guardarApartado() async {
    if (_guardando) return;

    final nombreCliente = _clienteController.text.trim();

    if (nombreCliente.isEmpty) {
      _mensaje('Escribe el nombre del cliente');
      return;
    }

    if (_diasApartado < 1 || _diasApartado > 30) {
      _mensaje(
        'Los días del apartado deben estar entre 1 y 30',
      );
      return;
    }

    final carrito = CarritoApartadoData.carrito;

    if (carrito.isEmpty) {
      _mensaje('Agrega al menos un producto');
      return;
    }

    final usuario = ServicioAuth.usuarioActual;
    final idUsuario = usuario?.idUsuario;

    if (idUsuario == null || idUsuario <= 0) {
      _mensaje(
        'No se encontró un idUsuario válido. '
        'Cierra sesión e inicia nuevamente.',
      );
      return;
    }

    for (var i = 0; i < carrito.length; i++) {
      final item = carrito[i];

      if (item.talla.idVariante == null ||
          item.talla.idVariante! <= 0) {
        _mensaje(
          'El producto ${i + 1} no tiene un idVariante válido. '
          'Selecciona nuevamente su talla.',
        );
        return;
      }

      if (item.cantidad <= 0) {
        _mensaje(
          'La cantidad del producto ${i + 1} no es válida.',
        );
        return;
      }

      if (item.cantidad > item.talla.stock) {
        _mensaje(
          'La cantidad del producto ${i + 1} supera '
          'las existencias disponibles.',
        );
        return;
      }
    }

    setState(() {
      _guardando = true;
    });

    try {
      final productos = carrito.map((item) {
        return item.toJson();
      }).toList();

      final respuesta = await ApiService.crearApartado(
        idUsuario: idUsuario,
        nombreCliente: nombreCliente,
        diasApartado: _diasApartado,
        productos: productos,
      );

      if (!mounted) return;

      CarritoApartadoData.limpiar();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            respuesta['mensaje']?.toString() ??
                'Apartado registrado correctamente',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _mensaje(
        'No se pudo registrar el apartado:\n$e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  void _mensaje(String mensaje) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final carrito = CarritoApartadoData.carrito;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Nuevo apartado',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _clienteController,
              enabled: !_guardando,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Nombre del cliente',
                prefixIcon: const Icon(Icons.person_outline),
                filled: true,
                fillColor: StyleColors.fondo,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: StyleColors.fondo,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Duración del apartado',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed:
                        !_guardando && _diasApartado > 1
                            ? () {
                                setState(() {
                                  _diasApartado--;
                                });
                              }
                            : null,
                    icon: const Icon(
                      Icons.remove_circle_outline,
                    ),
                  ),
                  Text(
                    '$_diasApartado días',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed:
                        !_guardando && _diasApartado < 30
                            ? () {
                                setState(() {
                                  _diasApartado++;
                                });
                              }
                            : null,
                    icon: const Icon(
                      Icons.add_circle_outline,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Productos del apartado',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed:
                      _guardando ? null : _agregarProductos,
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Expanded(
              child: carrito.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 55,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Aún no hay productos agregados',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: _guardando
                                ? null
                                : _agregarProductos,
                            icon: const Icon(Icons.add),
                            label: const Text(
                              'Agregar productos',
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: carrito.length,
                      itemBuilder: (context, index) {
                        final item = carrito[index];

                        return Container(
                          margin: const EdgeInsets.only(
                            bottom: 12,
                          ),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(10),
                                child: Container(
                                  width: 65,
                                  height: 65,
                                  color: StyleColors.fondo,
                                  child: Image.asset(
                                    'assets/images/${item.color.imagen}',
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) =>
                                        const Icon(
                                      Icons.image_not_supported,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item.producto.marca} '
                                      '${item.producto.modelo}',
                                      style: const TextStyle(
                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Color: ${item.color.color}',
                                    ),
                                    Text(
                                      'Talla: ${item.talla.talla}',
                                    ),
                                    Text(
                                      'Cantidad: ${item.cantidad}',
                                    ),
                                    Text(
                                      '\$${item.importe.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(
                                onPressed: _guardando
                                    ? null
                                    : () =>
                                        _eliminarProducto(index),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _fila(
                    'Total de productos',
                    '${CarritoApartadoData.totalProductos}',
                  ),
                  const Divider(height: 22),
                  _fila(
                    'Total del apartado',
                    '\$${CarritoApartadoData.subtotal.toStringAsFixed(2)}',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed:
                    _guardando ? null : _guardarApartado,
                style: ElevatedButton.styleFrom(
                  backgroundColor: StyleColors.resaltado,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      Colors.grey.shade400,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                ),
                child: _guardando
                    ? const SizedBox(
                        width: 23,
                        height: 23,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Guardar apartado',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fila(String titulo, String valor) {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,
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
