
import 'package:flutter/material.dart';
import 'package:zapcontrol/services/api_service.dart';
import 'package:zapcontrol/services/servicio_auth.dart';

class DetalleApartadoScreen extends StatefulWidget {
  final int idApartado;

  const DetalleApartadoScreen({super.key, required this.idApartado});

  @override
  State<DetalleApartadoScreen> createState() =>
      _DetalleApartadoScreenState();
}

class _DetalleApartadoScreenState extends State<DetalleApartadoScreen> {
  bool _cargando = true;
  bool _procesandoAbono = false;

  String? _error;

  Map<String, dynamic>? _apartado;
  List<dynamic> _abonos = [];

  @override
  void initState() {
    super.initState();
    _cargarInformacion();
  }

  Future<void> _cargarInformacion() async {
    if (mounted) {
      setState(() {
        _cargando = true;
        _error = null;
      });
    }

    try {
      final resultados = await Future.wait([
        ApiService.obtenerDetalleApartado(widget.idApartado),
        ApiService.obtenerAbonos(widget.idApartado),
      ]);

      if (!mounted) return;

      setState(() {
        _apartado = Map<String, dynamic>.from(resultados[0] as Map);
        _abonos = resultados[1] as List<dynamic>;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    }
  }

  double _numero(dynamic valor) {
    if (valor is num) return valor.toDouble();

    return double.tryParse(valor?.toString() ?? '') ?? 0;
  }

  String _dinero(dynamic valor) {
    return '\$${_numero(valor).toStringAsFixed(2)}';
  }

  String _texto(dynamic valor) {
    if (valor == null || valor.toString().isEmpty) {
      return 'No disponible';
    }

    return valor.toString();
  }

  dynamic _obtenerCampo(Map abono, List<String> nombres) {
    for (final nombre in nombres) {
      final valor = abono[nombre];

      if (valor != null && valor.toString().isNotEmpty) {
        return valor;
      }
    }

    return null;
  }

  String _metodoPago(Map abono) {
    final metodo = _obtenerCampo(abono, [
      'metodoPago',
      'nombreMetodoPago',
      'metodo',
      'tipoPago',
      'formaPago',
      'nombreMetodo',
    ]);

    if (metodo != null) {
      return metodo.toString();
    }

    final idMetodo = _obtenerCampo(abono, [
      'idMetodoPago',
      'idMetodo',
    ]);

    switch (idMetodo?.toString()) {
      case '1':
        return 'Efectivo';
      case '2':
        return 'Tarjeta';
      case '3':
        return 'Transferencia';
      default:
        return 'No disponible';
    }
  }

  IconData _iconoMetodo(String metodo) {
    final texto = metodo.toLowerCase();

    if (texto.contains('tarjeta')) {
      return Icons.credit_card;
    }

    if (texto.contains('efectivo')) {
      return Icons.money;
    }

    if (texto.contains('transferencia')) {
      return Icons.account_balance;
    }

    return Icons.payments_outlined;
  }

  String _fecha(dynamic valor) {
    if (valor == null) return 'No disponible';

    final fecha = DateTime.tryParse(valor.toString());

    if (fecha == null) return valor.toString();

    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final anio = fecha.year;

    return '$dia/$mes/$anio';
  }

  double get _totalAbonado {
    return _abonos.fold<double>(0, (total, elemento) {
      if (elemento is! Map) return total;

      final cantidad = _obtenerCampo(elemento, [
        'cantidadAbonada',
        'cantidad',
        'monto',
        'abono',
      ]);

      return total + _numero(cantidad);
    });
  }

  double get _total {
    return _numero(_apartado?['total']);
  }

  double get _saldoPendiente {
    final saldo = _total - _totalAbonado;

    return saldo < 0 ? 0 : saldo;
  }

  Future<void> _registrarAbono() async {
    if (_procesandoAbono) return;

    final usuario = ServicioAuth.usuarioActual;

    if (usuario == null || usuario.idUsuario == null) {
      _mostrarMensaje(
        'No se pudo identificar al usuario que inició sesión.',
        error: true,
      );
      return;
    }

    if (_saldoPendiente <= 0) {
      _mostrarMensaje('Este apartado ya está liquidado.');
      return;
    }

    String cantidadTexto = '';

    int metodoSeleccionado = 1;
    String? errorCantidad;

    final resultado = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, actualizarDialogo) {
            return AlertDialog(
              title: const Text('Registrar abono'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo pendiente: ${_dinero(_saldoPendiente)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Cantidad a abonar',
                        prefixText: '\$ ',
                        border: const OutlineInputBorder(),
                        errorText: errorCantidad,
                      ),
                      onChanged: (valor) {
                        cantidadTexto = valor;

                        if (errorCantidad != null) {
                          actualizarDialogo(() {
                            errorCantidad = null;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Método de pago',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      initialValue: metodoSeleccionado,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 1,
                          child: Text('Efectivo'),
                        ),
                        DropdownMenuItem(
                          value: 2,
                          child: Text('Tarjeta'),
                        ),
                        DropdownMenuItem(
                          value: 3,
                          child: Text('Transferencia'),
                        ),
                      ],
                      onChanged: (valor) {
                        if (valor == null) return;

                        actualizarDialogo(() {
                          metodoSeleccionado = valor;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final cantidad = double.tryParse(
                      cantidadTexto.trim(),
                    );

                    if (cantidad == null || cantidad <= 0) {
                      actualizarDialogo(() {
                        errorCantidad =
                            'Ingresa una cantidad válida.';
                      });
                      return;
                    }

                    if (cantidad > _saldoPendiente) {
                      actualizarDialogo(() {
                        errorCantidad =
                            'La cantidad supera el saldo pendiente.';
                      });
                      return;
                    }

                    Navigator.pop(dialogContext, {
                      'cantidadAbonada': cantidad,
                      'idMetodoPago': metodoSeleccionado,
                    });
                  },
                  child: const Text('Registrar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (resultado == null || !mounted) return;

    setState(() {
      _procesandoAbono = true;
    });

    try {
      await ApiService.registrarAbono(
        idApartado: widget.idApartado,
        idUsuario: usuario.idUsuario!,
        idMetodoPago: resultado['idMetodoPago'] as int,
        cantidadAbonada: resultado['cantidadAbonada'] as double,
      );

      if (!mounted) return;

      _mostrarMensaje('Abono registrado correctamente.');

      await _cargarInformacion();
    } catch (e) {
      if (!mounted) return;

      _mostrarMensaje(
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _procesandoAbono = false;
        });
      }
    }
  }

  void _mostrarMensaje(String mensaje, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: error ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del apartado'),
        actions: [
          IconButton(
            onPressed: _cargando ? null : _cargarInformacion,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _mostrarError()
              : _apartado == null
                  ? const Center(
                      child: Text('No se encontró el apartado'),
                    )
                  : _mostrarDetalle(),
    );
  }

  Widget _mostrarError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 55,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _cargarInformacion,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mostrarDetalle() {
    final productos = _apartado!['productos'] is List
        ? _apartado!['productos'] as List
        : [];

    return RefreshIndicator(
      onRefresh: _cargarInformacion,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _seccion(
            titulo: 'Información del apartado',
            icono: Icons.receipt_long,
            contenido: Column(
              children: [
                _dato('Folio', '#${_texto(_apartado!['idApartado'])}'),
                _dato('Cliente', _texto(_apartado!['nombreCliente'])),
                _dato('Registrado por', _texto(_apartado!['usuario'])),
                _dato('Fecha de inicio', _fecha(_apartado!['fechaInicio'])),
                _dato('Fecha de vencimiento', _fecha(_apartado!['fechaFin'])),
                _dato(
                  'Duración',
                  '${_texto(_apartado!['diasApartado'])} días',
                ),
                _dato('Estado', _texto(_apartado!['estado'])),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _seccion(
            titulo: 'Productos apartados',
            icono: Icons.shopping_bag_outlined,
            contenido: productos.isEmpty
                ? const Text('No hay productos registrados.')
                : Column(
                    children: productos.map<Widget>((producto) {
                      if (producto is! Map) {
                        return const SizedBox.shrink();
                      }

                      final cantidad = producto['cantidad'] ?? 0;

                      final modelo = [
                        producto['marca'],
                        producto['modelo'],
                      ]
                          .where(
                            (e) =>
                                e != null && e.toString().isNotEmpty,
                          )
                          .join(' ');

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              modelo.isEmpty ? 'Producto' : modelo,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text('SKU: ${_texto(producto['sku'])}'),
                            Text(
                              'Color: ${_texto(producto['color'])} | '
                              'Talla: ${_texto(producto['talla'])}',
                            ),
                            Text('Cantidad: $cantidad'),
                            _dato(
                              'Precio unitario',
                              _dinero(producto['precioUnitario']),
                            ),
                            _dato(
                              'Importe',
                              _dinero(producto['importe']),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 16),
          _seccion(
            titulo: 'Resumen de pago',
            icono: Icons.payments_outlined,
            contenido: Column(
              children: [
                _dato('Total del apartado', _dinero(_total)),
                _dato('Total abonado', _dinero(_totalAbonado)),
                const Divider(),
                _dato(
                  'Saldo pendiente',
                  _dinero(_saldoPendiente),
                  destacado: true,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saldoPendiente > 0 && !_procesandoAbono
                        ? _registrarAbono
                        : null,
                    icon: _procesandoAbono
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.add_card),
                    label: Text(
                      _procesandoAbono
                          ? 'Registrando abono...'
                          : 'Registrar abono',
                    ),
                  ),
                ),
                if (_saldoPendiente <= 0) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Este apartado ya está liquidado.',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          _seccion(
            titulo: 'Historial de abonos',
            icono: Icons.history,
            contenido: _abonos.isEmpty
                ? const Text('Todavía no hay abonos registrados.')
                : Column(
                    children: _abonos.map<Widget>((abono) {
                      if (abono is! Map) {
                        return const SizedBox.shrink();
                      }

                      final cantidad = _obtenerCampo(abono, [
                        'cantidadAbonada',
                        'cantidad',
                        'monto',
                        'abono',
                      ]);

                      final metodo = _metodoPago(abono);

                      final usuario = _obtenerCampo(abono, [
                        'usuario',
                        'nombreUsuario',
                        'nombreCompleto',
                        'registradoPor',
                        'usuarioRegistro',
                      ]);

                      final fecha = _obtenerCampo(abono, [
                        'fechaAbono',
                        'fecha',
                        'fechaRegistro',
                      ]);

                      final idAbono = _obtenerCampo(abono, [
                        'idAbono',
                        'id',
                      ]);

                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      idAbono != null
                                          ? 'Abono #$idAbono'
                                          : 'Abono',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _dinero(cantidad),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              _filaAbono(
                                icono: _iconoMetodo(metodo),
                                etiqueta: 'Método de pago',
                                valor: metodo,
                              ),
                              _filaAbono(
                                icono: Icons.person_outline,
                                etiqueta: 'Registrado por',
                                valor: _texto(usuario),
                              ),
                              _filaAbono(
                                icono: Icons.calendar_today_outlined,
                                etiqueta: 'Fecha',
                                valor: _fecha(fecha),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filaAbono({
    required IconData icono,
    required String etiqueta,
    required String valor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 19, color: Colors.grey),
          const SizedBox(width: 9),
          SizedBox(
            width: 115,
            child: Text(
              etiqueta,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _seccion({
    required String titulo,
    required IconData icono,
    required Widget contenido,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            contenido,
          ],
        ),
      ),
    );
  }

  Widget _dato(
    String etiqueta,
    String valor, {
    bool destacado = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              etiqueta,
              style: TextStyle(
                fontWeight: destacado
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: destacado
                    ? FontWeight.bold
                    : FontWeight.normal,
                fontSize: destacado ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
