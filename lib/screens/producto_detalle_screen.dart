import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/sesion_usuario.dart';
import 'editar_producto_screen.dart';
import 'product_qr_screen.dart';

/// Pantalla de detalle de un producto: imagen grande, precio, SKU y
/// desglose de stock por talla. Admin/Empleado ven un acceso para
/// editar (incluye ajustar stock por talla); Cliente ve un selector
/// de talla + cantidad para comprar.
class ProductoDetalleScreen extends StatefulWidget {
  final Map<String, dynamic> producto;

  const ProductoDetalleScreen({super.key, required this.producto});

  @override
  State<ProductoDetalleScreen> createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends State<ProductoDetalleScreen> {
  late Map<String, dynamic> producto;
  String? tallaSeleccionada;
  int cantidad = 1;
  bool comprando = false;

  @override
  void initState() {
    super.initState();
    producto = widget.producto;
  }

  Future<void> _recargar() async {
    final actualizado = await ApiService.buscarProducto(
      producto["id_producto"].toString(),
    );
    if (actualizado != null && mounted) {
      setState(() {
        producto = actualizado;
        tallaSeleccionada = null;
        cantidad = 1;
      });
    }
  }

  List get _tallas => producto["tallas"] is List ? producto["tallas"] : [];

  int _stockDeTalla(String talla) {
    for (final t in _tallas) {
      if (t["talla"].toString() == talla) {
        return int.tryParse(t["stock"].toString()) ?? 0;
      }
    }
    return 0;
  }

  String? _idTallaSeleccionada() {
    for (final t in _tallas) {
      if (t["talla"].toString() == tallaSeleccionada) {
        return t["id_talla"].toString();
      }
    }
    return null;
  }

  Future<void> _comprar() async {
    final idTalla = _idTallaSeleccionada();
    if (idTalla == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Elige una talla")),
      );
      return;
    }

    setState(() => comprando = true);

    final ok = await ApiService.registrarMovimiento(
      idTalla: idTalla,
      tipoMovimiento: "Venta",
      cantidad: cantidad.toString(),
    );

    if (!mounted) return;
    setState(() => comprando = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Compra realizada correctamente")),
      );
      await _recargar();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo completar la compra")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final imagen = (producto["imagen"] ?? "").toString();
    final puedeEditar = SesionUsuario.puede("gestionar_productos");
    final puedeComprar = SesionUsuario.puede("comprar_producto");
    final stockMaxTallaSeleccionada = tallaSeleccionada != null
        ? _stockDeTalla(tallaSeleccionada!)
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(producto["nombre"] ?? "Producto"),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            tooltip: "Ver código QR",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductQrScreen(
                    idProducto: producto["id_producto"].toString(),
                  ),
                ),
              );
            },
          ),
          if (puedeEditar)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: "Editar producto",
              onPressed: () async {
                final r = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditarProductoScreen(producto: producto),
                  ),
                );
                if (r == true) await _recargar();
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: imagen.isNotEmpty
                ? Image.network(
                    "${ApiService.baseUrl}/$imagen",
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 220,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image_not_supported, size: 64),
                    ),
                  )
                : Container(
                    height: 220,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.inventory_2, size: 64),
                  ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  producto["nombre"] ?? "",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                "\$${producto["precio"]}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(producto["categoria"] ?? "")),
              if ((producto["color"] ?? "").toString().isNotEmpty)
                Chip(label: Text(producto["color"])),
              if ((producto["sku"] ?? "").toString().isNotEmpty)
                Chip(label: Text("SKU: ${producto["sku"]}")),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            "Stock por talla",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 10),
          ..._tallas.map((t) {
            final stock = int.tryParse(t["stock"].toString()) ?? 0;
            final disponible = stock > 0;
            final talla = t["talla"].toString();
            final esSeleccionada = talla == tallaSeleccionada;

            return Card(
              elevation: 0,
              color: esSeleccionada
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Colors.grey.shade100,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                onTap: puedeComprar && disponible
                    ? () => setState(() {
                          tallaSeleccionada = talla;
                          cantidad = 1;
                        })
                    : null,
                title: Text(
                  talla,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  disponible ? "$stock unidades disponibles" : "Sin stock",
                ),
                trailing: Chip(
                  label: Text(disponible ? "Disponible" : "Agotado"),
                  backgroundColor: disponible
                      ? Colors.green.withOpacity(.15)
                      : Colors.red.withOpacity(.15),
                  labelStyle: TextStyle(
                    color: disponible ? Colors.green[800] : Colors.red[800],
                  ),
                ),
              ),
            );
          }),

          if (puedeComprar && tallaSeleccionada != null) ...[
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Talla $tallaSeleccionada"),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: cantidad > 1
                                  ? () => setState(() => cantidad--)
                                  : null,
                            ),
                            Text(
                              "$cantidad",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: cantidad < stockMaxTallaSeleccionada
                                  ? () => setState(() => cantidad++)
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: comprando ? null : _comprar,
                        icon: comprando
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.shopping_cart_checkout),
                        label: const Text("Comprar"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
