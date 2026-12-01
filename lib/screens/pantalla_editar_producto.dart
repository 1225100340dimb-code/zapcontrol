
import 'package:flutter/material.dart';
import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/services/api_service.dart';
import 'package:zapcontrol/services/catalogo_productos_service.dart';

class PantallaEditarProducto extends StatefulWidget {
  final Producto producto;

  const PantallaEditarProducto({
    super.key,
    required this.producto,
  });

  @override
  State<PantallaEditarProducto> createState() =>
      _PantallaEditarProductoState();
}

class _PantallaEditarProductoState extends State<PantallaEditarProducto> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _skuController;
  late final TextEditingController _marcaController;
  late final TextEditingController _modeloController;
  late final TextEditingController _precioController;

  List<Map<String, dynamic>> _categorias = [];
  List<Map<String, dynamic>> _colores = [];

  int? _idCategoria;
  bool _cargando = true;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    _skuController = TextEditingController(
      text: widget.producto.sku,
    );

    _marcaController = TextEditingController(
      text: widget.producto.marca,
    );

    _modeloController = TextEditingController(
      text: widget.producto.modelo,
    );

    _precioController = TextEditingController(
      text: widget.producto.precio.toString(),
    );

    _idCategoria = widget.producto.idCategoria;

    _cargarDatos();
  }

  @override
  void dispose() {
    _skuController.dispose();
    _marcaController.dispose();
    _modeloController.dispose();
    _precioController.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    try {
      final resultados = await Future.wait([
        ApiService.obtenerCategorias(),
        ApiService.obtenerVariantesProducto(
          widget.producto.idProducto,
        ),
      ]);

      final categoriasRespuesta = resultados[0] as List<dynamic>;
      final productoRespuesta =
          resultados[1] as Map<String, dynamic>;

      final categorias = categoriasRespuesta
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      final coloresRespuesta =
          productoRespuesta['colores'] as List? ?? [];

      final colores = coloresRespuesta
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (!mounted) return;

      setState(() {
        _categorias = categorias;
        _colores = colores;

        // Se utilizan los datos más recientes de la API.
        _skuController.text =
            productoRespuesta['sku']?.toString() ??
                _skuController.text;

        _marcaController.text =
            productoRespuesta['marca']?.toString() ??
                _marcaController.text;

        _modeloController.text =
            productoRespuesta['modelo']?.toString() ??
                _modeloController.text;

        _precioController.text =
            productoRespuesta['precio']?.toString() ??
                _precioController.text;

        _idCategoria = _convertirEntero(
          productoRespuesta['idCategoria'],
        );

        if (_idCategoria != null &&
            !_categorias.any(
              (categoria) =>
                  _convertirEntero(categoria['idCategoria']) ==
                  _idCategoria,
            )) {
          _idCategoria = null;
        }

        _cargando = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
        _error = e.toString();
      });
    }
  }

  int? _convertirEntero(dynamic valor) {
    if (valor == null) return null;
    if (valor is int) return valor;
    return int.tryParse(valor.toString());
  }

  Future<void> _guardarCambios() async {
    if (!_formKey.currentState!.validate()) return;

    if (_idCategoria == null) {
      _mostrarMensaje('Selecciona una categoría.');
      return;
    }

    final precio = double.tryParse(
      _precioController.text.trim().replaceAll(',', '.'),
    );

    if (precio == null || precio <= 0) {
      _mostrarMensaje('Ingresa un precio válido.');
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      await ApiService.actualizarProducto(
        idProducto: widget.producto.idProducto,
        sku: _skuController.text.trim(),
        marca: _marcaController.text.trim(),
        modelo: _modeloController.text.trim(),
        precio: precio,
        idCategoria: _idCategoria!,
      );

      await CatalogoProductosService.actualizarProductos();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Producto actualizado correctamente.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _mostrarMensaje('No se pudo actualizar el producto: $e');
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  Widget _campoTexto({
    required String etiqueta,
    required TextEditingController controller,
    required String? Function(String?) validar,
    TextInputType? tipo,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: tipo,
        decoration: InputDecoration(
          labelText: etiqueta,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: validar,
      ),
    );
  }

  Widget _construirColores() {
    if (_colores.isEmpty) {
      return const Text('Este producto no tiene colores registrados.');
    }

    return Column(
      children: _colores.map((color) {
        final nombreColor =
            color['color']?.toString() ?? 'Sin nombre';

        final imagen =
            color['imagen']?.toString() ?? '';

        final tallas = (color['tallas'] as List? ?? [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.palette_outlined),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        nombreColor,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                if (imagen.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Imagen: $imagen',
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Text(
                  'Variantes y existencias',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (tallas.isEmpty)
                  const Text('Sin tallas registradas.')
                else
                  ...tallas.map((talla) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.checkroom_outlined,
                      ),
                      title: Text(
                        'Talla ${talla['talla'] ?? '-'}',
                      ),
                      subtitle: Text(
                        'Código: ${talla['codigoBarras'] ?? '-'}',
                      ),
                      trailing: Text(
                        'Stock: ${talla['stock'] ?? 0}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar producto'),
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _cargando = true;
                              _error = null;
                            });
                            _cargarDatos();
                          },
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      const Text(
                        'Información del producto',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 18),

                      _campoTexto(
                        etiqueta: 'SKU',
                        controller: _skuController,
                        validar: (valor) {
                          if (valor == null ||
                              valor.trim().isEmpty) {
                            return 'Ingresa el SKU.';
                          }
                          return null;
                        },
                      ),

                      _campoTexto(
                        etiqueta: 'Marca',
                        controller: _marcaController,
                        validar: (valor) {
                          if (valor == null ||
                              valor.trim().isEmpty) {
                            return 'Ingresa la marca.';
                          }
                          return null;
                        },
                      ),

                      _campoTexto(
                        etiqueta: 'Modelo',
                        controller: _modeloController,
                        validar: (valor) {
                          if (valor == null ||
                              valor.trim().isEmpty) {
                            return 'Ingresa el modelo.';
                          }
                          return null;
                        },
                      ),

                      _campoTexto(
                        etiqueta: 'Precio',
                        controller: _precioController,
                        tipo: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validar: (valor) {
                          final precio = double.tryParse(
                            (valor ?? '').replaceAll(',', '.'),
                          );

                          if (precio == null || precio <= 0) {
                            return 'Ingresa un precio válido.';
                          }
                          return null;
                        },
                      ),

                      DropdownButtonFormField<int>(
                        value: _idCategoria,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Categoría',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _categorias.map((categoria) {
                          final id = _convertirEntero(
                            categoria['idCategoria'],
                          );

                          return DropdownMenuItem<int>(
                            value: id,
                            child: Text(
                              categoria['categoria']?.toString() ??
                                  'Sin nombre',
                            ),
                          );
                        }).where((item) => item.value != null).toList(),
                        onChanged: (valor) {
                          setState(() {
                            _idCategoria = valor;
                          });
                        },
                        validator: (valor) {
                          if (valor == null) {
                            return 'Selecciona una categoría.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 28),

                      const Text(
                        'Colores y variantes registradas',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      _construirColores(),

                      const SizedBox(height: 20),

                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _guardando
                              ? null
                              : _guardarCambios,
                          icon: _guardando
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: Text(
                            _guardando
                                ? 'Guardando...'
                                : 'Guardar cambios',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
