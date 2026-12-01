
import 'package:flutter/material.dart';
import 'package:zapcontrol/core/style_colors.dart';
import 'package:zapcontrol/data/carrito_data.dart';
import 'package:zapcontrol/screens/pantalla_venta_registrada.dart';
import 'package:zapcontrol/widgets/carrito_card.dart';
import 'package:zapcontrol/services/api_service.dart';
import 'package:zapcontrol/services/servicio_auth.dart';

class VentaScreen extends StatefulWidget {
  const VentaScreen({
    super.key,
  });

  @override
  State<VentaScreen> createState() => _VentaScreenState();
}

class _VentaScreenState extends State<VentaScreen> {
  bool _procesandoVenta = false;

  Future<void> _procesarVenta() async {
    if (_procesandoVenta) return;

    if (CarritoData.carrito.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Agrega productos al carrito antes de procesar la venta.',
          ),
        ),
      );
      return;
    }

    final usuario = ServicioAuth.usuarioActual;
    final int? idUsuario = usuario?.idUsuario;

    if (idUsuario == null || idUsuario <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo identificar al usuario que realiza la venta.',
          ),
        ),
      );
      return;
    }

    final List<Map<String, dynamic>> productos = [];

    for (final item in CarritoData.carrito) {
      if (item.idVariante <= 0 || item.cantidad <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Hay productos sin una variante válida en el carrito.',
            ),
          ),
        );
        return;
      }

      productos.add({
        'idVariante': item.idVariante,
        'cantidad': item.cantidad,
        'descuento': 0,
      });
    }

    setState(() {
      _procesandoVenta = true;
    });

    try {
      final respuesta = await ApiService.crearVenta(
        idUsuarioVendedor: idUsuario,
        idOrigen: 1,
        productos: productos,
      );

      if (!mounted) return;

      CarritoData.carrito.clear();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PantallaVentaRegistrada(
            datosVenta: respuesta,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo registrar la venta: $e'),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _procesandoVenta = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            const Text('Nueva venta'),
          ],
        ),
        titleTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
          color: Colors.black,
          fontSize: 22,
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.qr_code_scanner),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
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
            ),

            const SizedBox(height: 16),

            CarritoData.carrito.isNotEmpty
                ? Expanded(
                    child: ListView.builder(
                      itemCount: CarritoData.carrito.length,
                      itemBuilder: (BuildContext context, int index) {
                        final item = CarritoData.carrito[index];

                        return CarritoCard(
                          venta: item,
                        );
                      },
                    ),
                  )
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: const Text(
                      "Aún no hay productos en el carrito. Buscalos arriba o usa el scanner",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Column(
                children: [
                  _buildDetailRow(
                    'Subtotal',
                    '\$${CarritoData.total.toStringAsFixed(2)}',
                  ),
                  const Divider(height: 24, color: Colors.grey),
                  _buildDetailRow('Descuento', '\$0.00'),
                  const Divider(height: 24, color: Colors.grey),
                  _buildDetailRow(
                    'Total',
                    '\$${CarritoData.total.toStringAsFixed(2)}',
                  ),
                  const Divider(height: 24, color: Colors.grey),
                ],
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _procesandoVenta ? null : _procesarVenta,
                style: ElevatedButton.styleFrom(
                  backgroundColor: StyleColors.resaltado,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: _procesandoVenta
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Procesar venta',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
