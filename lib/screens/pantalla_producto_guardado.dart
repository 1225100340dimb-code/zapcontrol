import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:zapcontrol/models/producto.dart';
import 'package:zapcontrol/widgets/codigo_barras.dart';

const Color _azul = Color(0xFF2F5FE3);
const Color _gris = Color(0xFFEEF1F6);
const Color _borde = Color(0xFFDDE3EC);
const Color _textoSuave = Color(0xFF5B6577);

class PantallaProductoGuardado extends StatelessWidget {
  final Producto producto;

  const PantallaProductoGuardado({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    // Contar todas las tallas de las presentaciones.
    final int n = producto.colores.fold<int>(
      0,
      (total, presentacion) => total + presentacion.tallas.length,
    );

    // Calcular las existencias totales.
    final int totalPares = producto.colores.fold<int>(
      0,
      (total, presentacion) => total + presentacion.stockTotal,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Producto guardado',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFFE3F5EA),
                child: Icon(Icons.check, color: Color(0xFF2E9E5B)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${producto.marca} ${producto.modelo}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      '$n ${n == 1 ? 'variante' : 'variantes'} · $totalPares pares',
                      style: const TextStyle(color: _textoSuave, fontSize: 13),
                    ),
                    Text(
                      'SKU ${producto.sku}',
                      style: const TextStyle(color: _textoSuave, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Presentaciones registradas',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 12),

          ...producto.colores.map((presentacion) {
            final nombreColor = presentacion.color;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _borde),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          presentacion.imagen,
                          width: 105,
                          height: 105,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 105,
                              height: 105,
                              color: _gris,
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: _textoSuave,
                                size: 32,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Color',
                              style: TextStyle(
                                color: _textoSuave,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              nombreColor,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${presentacion.tallas.length} tallas',
                              style: const TextStyle(
                                color: _textoSuave,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: _borde),
                  const Text(
                    'Variantes',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 10),

                  ...presentacion.tallas.map((variante) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _gris,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Talla ${variante.talla}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${variante.stock} pares',
                                style: const TextStyle(color: _textoSuave),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Código de barras',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: CodigoBarras(ean13: variante.codigoBarras),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Código QR',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: QrImageView(
                              data: variante.codigoBarras,
                              version: QrVersions.auto,
                              size: 140,
                              backgroundColor: Colors.white,
                              errorCorrectionLevel: QrErrorCorrectLevel.M,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Text(
                              variante.codigoBarras,
                              style: const TextStyle(
                                letterSpacing: 2,
                                color: _textoSuave,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          }),

          const SizedBox(height: 8),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        'Se prepararon $n etiquetas para imprimir.',
                      ),
                    ),
                  );
              },
              style: FilledButton.styleFrom(
                backgroundColor: _azul,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Imprimir $n ${n == 1 ? 'etiqueta' : 'etiquetas'}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Registrar otro producto'),
          ),
        ],
      ),
    );
  }
}
