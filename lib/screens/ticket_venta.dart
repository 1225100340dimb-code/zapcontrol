import 'package:flutter/material.dart';
import 'package:zapcontrol/core/style_colors.dart';
import 'package:zapcontrol/services/api_service.dart';

class TicketVenta extends StatefulWidget {
  final Map<String, dynamic>? datosVenta;

  const TicketVenta({super.key, this.datosVenta});

  @override
  State<TicketVenta> createState() => _TicketVentaState();
}

class _TicketVentaState extends State<TicketVenta> {
  late Map<String, dynamic> _datosVenta;

  List<Map<String, dynamic>> _productos = [];

  bool _cargando = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    _datosVenta = Map<String, dynamic>.from(widget.datosVenta ?? {});

    _cargarDetalleVenta();
  }

  Future<void> _cargarDetalleVenta() async {
    final dynamic idRaw = _datosVenta['idVenta'];
    final int idVenta = int.tryParse(idRaw?.toString() ?? '') ?? 0;

    if (idVenta <= 0) {
      _prepararProductos();
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final respuesta = await ApiService.obtenerDetalleVenta(idVenta);

      Map<String, dynamic> detalle = Map<String, dynamic>.from(respuesta);

      if (detalle['venta'] is Map) {
        detalle = Map<String, dynamic>.from(detalle['venta']);
      }

      if (!mounted) return;

      setState(() {
        _datosVenta = {..._datosVenta, ...detalle};

        _prepararProductos();
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'No se pudo cargar el detalle de la venta.';
        _prepararProductos();
        _cargando = false;
      });
    }
  }

  void _prepararProductos() {
    final dynamic lista =
        _datosVenta['productos'] ??
        _datosVenta['detalles'] ??
        _datosVenta['detalle'];

    if (lista is List) {
      _productos = lista.map((producto) {
        return Map<String, dynamic>.from(producto);
      }).toList();
    }
  }

  double _numero(dynamic valor) {
    if (valor == null) return 0;

    if (valor is num) {
      return valor.toDouble();
    }

    return double.tryParse(valor.toString().replaceAll(',', '')) ?? 0;
  }

  String _texto(dynamic valor, [String predeterminado = 'No disponible']) {
    if (valor == null || valor.toString().trim().isEmpty) {
      return predeterminado;
    }

    return valor.toString();
  }

  String _nombreProducto(Map<String, dynamic> producto) {
    final dynamic productoAnidado = producto['producto'];

    final Map<String, dynamic> datosProducto = productoAnidado is Map
        ? Map<String, dynamic>.from(productoAnidado)
        : producto;

    final partes =
        [
              datosProducto['marca'],
              datosProducto['modelo'],
              producto['color'] ?? datosProducto['color'],
              producto['talla'] ?? datosProducto['talla'],
            ]
            .where(
              (valor) => valor != null && valor.toString().trim().isNotEmpty,
            )
            .map((valor) => valor.toString())
            .toList();

    return partes.isEmpty ? 'Producto' : partes.join(' ');
  }

  double _importeProducto(Map<String, dynamic> producto) {
    final double importe = _numero(
      producto['importe'] ?? producto['subtotal'] ?? producto['total'],
    );

    if (importe > 0) return importe;

    final double precio = _numero(
      producto['precioUnitario'] ??
          producto['precio'] ??
          producto['precioVenta'],
    );

    final double cantidad = _numero(producto['cantidad']);

    return precio * cantidad;
  }

  double get _totalCalculado {
    return _productos.fold<double>(
      0,
      (suma, producto) => suma + _importeProducto(producto),
    );
  }

  double get _total {
    final double total = _numero(_datosVenta['total']);
    return total > 0 ? total : _totalCalculado;
  }

  double get _subtotal {
    final double subtotal = _numero(_datosVenta['subtotal']);
    return subtotal > 0 ? subtotal : _total / 1.16;
  }

  double get _iva {
    final dynamic iva = _datosVenta['iva'];

    if (iva != null) {
      return _numero(iva);
    }

    return _total - _subtotal;
  }

  @override
  Widget build(BuildContext context) {
    final String folio = _texto(_datosVenta['folio']);
    final String fecha = _texto(
      _datosVenta['fecha'] ?? _datosVenta['fechaVenta'],
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios_outlined),
        ),
        title: const Text(
          "Ticket de venta",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: StyleColors.fondo, width: 3),
                borderRadius: BorderRadius.circular(30),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "ZapControl",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                  ),

                  const Text(
                    "Calzado que te lleva más lejos",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),

                  const SizedBox(height: 15),
                  Divider(color: StyleColors.fondo),

                  datoTicket("Folio:", folio),
                  datoTicket("Fecha:", fecha),

                  const SizedBox(height: 10),
                  Divider(color: StyleColors.fondo),
                  const SizedBox(height: 10),

                  const Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          "Producto",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          "Importe",
                          textAlign: TextAlign.right,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  if (_cargando)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_productos.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      child: Text(
                        'No hay productos disponibles para mostrar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _productos.length,
                      itemBuilder: (BuildContext context, int index) {
                        final producto = _productos[index];

                        final double cantidad = _numero(producto['cantidad']);

                        final double importe = _importeProducto(producto);

                        return Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _nombreProducto(producto),
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        Text(
                                          'Cantidad: ${cantidad.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      '\$${importe.toStringAsFixed(2)}',
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Divider(color: Colors.grey.shade300),
                          ],
                        );
                      },
                    ),

                  const SizedBox(height: 15),
                  Divider(color: StyleColors.fondo),

                  datoTicket("Subtotal:", "\$${_subtotal.toStringAsFixed(2)}"),

                  datoTicket("IVA (16%):", "\$${_iva.toStringAsFixed(2)}"),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total:",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        "\$${_total.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  Divider(color: StyleColors.fondo),
                  const SizedBox(height: 20),

                  const Text(
                    "¡Gracias por tu compra!",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    "Calidad y estilo en cada paso",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),

            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text(
                "Compartir como PDF",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget datoTicket(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: const TextStyle(color: Colors.grey)),

          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
