
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';

import 'package:zapcontrol/models/color_catalogo.dart';
import 'package:zapcontrol/models/talla.dart';
import 'package:zapcontrol/models/variante.dart';
import 'package:zapcontrol/models/color_producto.dart';
import 'package:zapcontrol/services/api.dart';

const Color _azul = Color(0xFF2F5FE3);
const Color _gris = Color(0xFFEEF1F6);
const Color _borde = Color(0xFFDDE3EC);
const Color _textoSuave = Color(0xFF5B6577);

class SeccionVariantes extends StatefulWidget {
  final List<ColorCatalogo> coloresDisponibles;
  final List<Talla> tallasDisponibles;

  const SeccionVariantes({
    super.key,
    required this.coloresDisponibles,
    required this.tallasDisponibles,
  });

  @override
  State<SeccionVariantes> createState() => SeccionVariantesState();
}

class SeccionVariantesState extends State<SeccionVariantes> {
  final ImagePicker _selectorImagen = ImagePicker();

  late List<ColorCatalogo> _coloresDisponibles;
  late List<Talla> _tallasDisponibles;

  final List<ColorProducto> _presentaciones = [];
  final List<Variante> _variantesActuales = [];

  ColorCatalogo? _colorSeleccionado;
  Talla? _tallaSeleccionada;

  XFile? _imagenSeleccionada;

  final TextEditingController _existencias = TextEditingController();

  List<ColorProducto> get presentaciones =>
      List.unmodifiable(_presentaciones);

  @override
  void initState() {
    super.initState();

    _coloresDisponibles = List.of(widget.coloresDisponibles);
    _tallasDisponibles = List.of(widget.tallasDisponibles);
  }

  @override
  void dispose() {
    _existencias.dispose();
    super.dispose();
  }

  // Mostrar mensajes al usuario.
  void _mostrarAviso(String mensaje, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor:
              error ? Colors.red.shade700 : Colors.green.shade700,
        ),
      );
  }

  // Convertir un código hexadecimal en Color.
  Color _obtenerColor(String codigoHex) {
    try {
      final codigo = codigoHex.replaceAll('#', '');

      return Color(
        int.parse('FF$codigo', radix: 16),
      );
    } catch (_) {
      return Colors.grey;
    }
  }

  // Seleccionar imagen desde cámara o galería.
  Future<void> _mostrarOpcionesImagen() async {
    final origen = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Tomar una fotografía'),
                onTap: () {
                  Navigator.pop(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Elegir de la galería'),
                onTap: () {
                  Navigator.pop(context, ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );

    if (origen == null) return;

    try {
      final imagen = await _selectorImagen.pickImage(
        source: origen,
        imageQuality: 85,
      );

      if (imagen != null && mounted) {
        setState(() {
          _imagenSeleccionada = imagen;
        });
      }
    } catch (e) {
      if (!mounted) return;

      _mostrarAviso(
        'No se pudo abrir la cámara o galería: $e',
        error: true,
      );
    }
  }

  // Registrar un color nuevo utilizando un Color Picker.
  Future<void> _mostrarFormularioColor() async {
    final nombreController = TextEditingController();

    Color colorSeleccionado = const Color(0xFF3478E5);
    String codigoHex = '#3478E5';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, actualizarDialogo) {
            return AlertDialog(
              title: const Text('Nuevo color'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del color',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'Selecciona un color',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 12),

                    ColorPicker(
                      pickerColor: colorSeleccionado,
                      onColorChanged: (color) {
                        actualizarDialogo(() {
                          colorSeleccionado = color;

                          final hexadecimal = color
                              .toARGB32()
                              .toRadixString(16)
                              .substring(2)
                              .toUpperCase();

                          codigoHex = '#$hexadecimal';
                        });
                      },
                      enableAlpha: false,
                      showLabel: true,
                      pickerAreaHeightPercent: 0.7,
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: colorSeleccionado,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _borde),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Text(
                          codigoHex,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
                  onPressed: () async {
                    final nombre = nombreController.text.trim();

                    if (nombre.isEmpty) {
                      _mostrarAviso(
                        'Escribe el nombre del color.',
                        error: true,
                      );
                      return;
                    }

                    final duplicado = _coloresDisponibles.any(
                      (color) =>
                          color.nombre.toLowerCase() ==
                          nombre.toLowerCase(),
                    );

                    if (duplicado) {
                      _mostrarAviso(
                        'Ese color ya está registrado.',
                        error: true,
                      );
                      return;
                    }

                    try {
                      final nuevoColor = await Api.registrarColor(
                        nombre: nombre,
                        codigoHex: codigoHex,
                      );

                      if (!mounted) return;

                      setState(() {
                        _coloresDisponibles.add(nuevoColor);
                        _colorSeleccionado = nuevoColor;
                      });

                      Navigator.pop(dialogContext);

                      _mostrarAviso(
                        'Color registrado correctamente.',
                      );
                    } catch (e) {
                      _mostrarAviso(
                        e.toString(),
                        error: true,
                      );
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    nombreController.dispose();
  }

  // Registrar una talla nueva.
  Future<void> _mostrarFormularioTalla() async {
    final tallaController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Nueva talla'),
          content: TextField(
            controller: tallaController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Talla',
              hintText: 'Ej. 26',
              border: OutlineInputBorder(),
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
              onPressed: () async {
                final nombre = tallaController.text.trim();

                if (nombre.isEmpty) {
                  _mostrarAviso(
                    'Escribe una talla.',
                    error: true,
                  );
                  return;
                }

                final duplicado = _tallasDisponibles.any(
                  (talla) =>
                      talla.talla.toLowerCase() ==
                      nombre.toLowerCase(),
                );

                if (duplicado) {
                  _mostrarAviso(
                    'Esa talla ya está registrada.',
                    error: true,
                  );
                  return;
                }

                try {
                  final nuevaTalla = await Api.registrarTalla(
                    talla: nombre,
                  );

                  if (!mounted) return;

                  setState(() {
                    _tallasDisponibles.add(nuevaTalla);
                    _tallaSeleccionada = nuevaTalla;
                  });

                  Navigator.pop(dialogContext);

                  _mostrarAviso(
                    'Talla registrada correctamente.',
                  );
                } catch (e) {
                  _mostrarAviso(
                    e.toString(),
                    error: true,
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    tallaController.dispose();
  }

  // Agregar una variante temporal.
  void _agregarVariante() {
    final stock = int.tryParse(_existencias.text.trim());

    if (_tallaSeleccionada == null) {
      _mostrarAviso(
        'Selecciona una talla.',
        error: true,
      );
      return;
    }

    if (stock == null || stock < 0) {
      _mostrarAviso(
        'Ingresa una existencia válida.',
        error: true,
      );
      return;
    }

    final existe = _variantesActuales.any(
      (variante) =>
          variante.idTalla == _tallaSeleccionada!.idTalla,
    );

    if (existe) {
      _mostrarAviso(
        'Esa talla ya fue agregada.',
        error: true,
      );
      return;
    }

    setState(() {
      _variantesActuales.add(
        Variante.nueva(
          idTalla: _tallaSeleccionada!.idTalla,
          talla: _tallaSeleccionada!.talla,
          stock: stock,
        ),
      );

      _existencias.clear();
      _tallaSeleccionada = null;
    });
  }

  // Eliminar una variante temporal.
  void _eliminarVariante(int indice) {
    setState(() {
      _variantesActuales.removeAt(indice);
    });
  }

  // Agregar una presentación al producto.
  void _agregarPresentacion() {
    if (_colorSeleccionado == null) {
      _mostrarAviso(
        'Selecciona un color.',
        error: true,
      );
      return;
    }

    if (_imagenSeleccionada == null) {
      _mostrarAviso(
        'Selecciona una imagen para esta presentación.',
        error: true,
      );
      return;
    }

    if (_variantesActuales.isEmpty) {
      _mostrarAviso(
        'Agrega al menos una talla.',
        error: true,
      );
      return;
    }

    final existe = _presentaciones.any(
      (presentacion) =>
          presentacion.idColor == _colorSeleccionado!.idColor,
    );

    if (existe) {
      _mostrarAviso(
        'Ya agregaste una presentación con ese color.',
        error: true,
      );
      return;
    }

    final presentacion = ColorProducto.nuevo(
      color: _colorSeleccionado!,
      imagen: _imagenSeleccionada!.path,
      variantes: List.of(_variantesActuales),
    );

    setState(() {
      _presentaciones.add(presentacion);

      _imagenSeleccionada = null;
      _colorSeleccionado = null;
      _variantesActuales.clear();
      _tallaSeleccionada = null;
      _existencias.clear();
    });

    _mostrarAviso(
      'Presentación agregada correctamente.',
    );
  }

  // Eliminar una presentación.
  void _eliminarPresentacion(int indice) {
    setState(() {
      _presentaciones.removeAt(indice);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Presentaciones del producto',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Agrega una imagen, un color y las tallas correspondientes.',
          style: TextStyle(color: _textoSuave),
        ),

        const SizedBox(height: 18),

        // Imagen de la presentación.
        const Text(
          'Imagen de la presentación',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),

        const SizedBox(height: 10),

        InkWell(
          onTap: _mostrarOpcionesImagen,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: _gris,
              border: Border.all(color: _borde),
              borderRadius: BorderRadius.circular(12),
            ),
            child: _imagenSeleccionada == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 38,
                        color: _textoSuave,
                      ),
                      SizedBox(height: 8),
                      Text('Tomar foto o elegir imagen'),
                      SizedBox(height: 4),
                      Text(
                        'Toca aquí para seleccionar',
                        style: TextStyle(
                          color: _textoSuave,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.file(
                      File(_imagenSeleccionada!.path),
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.contain,
                    ),
                  ),
          ),
        ),

        if (_imagenSeleccionada != null)
          TextButton.icon(
            onPressed: _mostrarOpcionesImagen,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Cambiar imagen'),
          ),

        const SizedBox(height: 20),

        // ------------------------------------------
        // SELECCIÓN DE COLOR
        // ------------------------------------------

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Seleccionar color',
              style: TextStyle(
                color: _textoSuave,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),

            TextButton(
              onPressed: _mostrarFormularioColor,
              child: const Text(
                '+ Nuevo color',
                style: TextStyle(
                  color: _azul,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        DropdownButtonFormField<ColorCatalogo>(
          value: _colorSeleccionado,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: _gris,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _azul),
            ),
          ),
          hint: Text(
            _coloresDisponibles.isEmpty
                ? 'No hay colores registrados'
                : 'Selecciona un color',
          ),
          items: _coloresDisponibles.map((color) {
            return DropdownMenuItem<ColorCatalogo>(
              value: color,
              child: Row(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: _obtenerColor(color.codigoHex),
                      shape: BoxShape.circle,
                      border: Border.all(color: _borde),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(color.nombre),
                ],
              ),
            );
          }).toList(),
          onChanged: _coloresDisponibles.isEmpty
              ? null
              : (color) {
                  setState(() {
                    _colorSeleccionado = color;
                  });
                },
        ),

        const SizedBox(height: 20),

        // ------------------------------------------
        // SELECCIÓN DE TALLA
        // ------------------------------------------

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Seleccionar talla',
              style: TextStyle(
                color: _textoSuave,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),

            TextButton(
              onPressed: _mostrarFormularioTalla,
              child: const Text(
                '+ Nueva talla',
                style: TextStyle(
                  color: _azul,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        DropdownButtonFormField<Talla>(
          value: _tallaSeleccionada,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: _gris,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _azul),
            ),
          ),
          hint: Text(
            _tallasDisponibles.isEmpty
                ? 'No hay tallas registradas'
                : 'Selecciona una talla',
          ),
          items: _tallasDisponibles.map((talla) {
            return DropdownMenuItem<Talla>(
              value: talla,
              child: Text(talla.talla),
            );
          }).toList(),
          onChanged: _tallasDisponibles.isEmpty
              ? null
              : (talla) {
                  setState(() {
                    _tallaSeleccionada = talla;
                  });
                },
        ),

        const SizedBox(height: 12),

        // Existencias.
        TextField(
          controller: _existencias,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Existencias',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Agregar talla a la presentación.
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _agregarVariante,
            icon: const Icon(Icons.add),
            label: const Text('Agregar talla'),
          ),
        ),

        // ------------------------------------------
        // TALLAS AGREGADAS
        // ------------------------------------------

        if (_variantesActuales.isNotEmpty) ...[
          const SizedBox(height: 12),

          const Text(
            'Tallas agregadas',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 6),

          ..._variantesActuales.asMap().entries.map((entrada) {
            final variante = entrada.value;

            return Card(
              elevation: 0,
              color: _gris,
              child: ListTile(
                title: Text('Talla ${variante.talla}'),
                subtitle: Text(
                  'Existencias: ${variante.stock}',
                ),
                trailing: IconButton(
                  onPressed: () =>
                      _eliminarVariante(entrada.key),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ),
            );
          }),
        ],

        const SizedBox(height: 16),

        // Agregar presentación.
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _agregarPresentacion,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Agregar presentación'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _azul,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),

        // ------------------------------------------
        // PRESENTACIONES AGREGADAS
        // ------------------------------------------

        if (_presentaciones.isNotEmpty) ...[
          const SizedBox(height: 24),

          const Text(
            'Presentaciones agregadas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ..._presentaciones.asMap().entries.map((entrada) {
            final indice = entrada.key;
            final presentacion = entrada.value;

            final totalStock = presentacion.variantes.fold<int>(
              0,
              (total, variante) => total + variante.stock,
            );

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(presentacion.imagen),
                        width: 85,
                        height: 85,
                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            presentacion.color.nombre,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            '${presentacion.variantes.length} tallas',
                            style: const TextStyle(
                              color: _textoSuave,
                            ),
                          ),

                          Text(
                            'Existencias totales: $totalStock',
                            style: const TextStyle(
                              color: _textoSuave,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      tooltip: 'Eliminar presentación',
                      onPressed: () =>
                          _eliminarPresentacion(indice),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}
