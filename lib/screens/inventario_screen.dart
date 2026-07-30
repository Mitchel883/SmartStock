import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'escaner_screen.dart';

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({super.key});

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  List productos = [];
  bool cargando = true;

  Map<String, dynamic>? productoEscaneado;

  String? productoSeleccionado;
  String tipoMovimiento = "Entrada";
  final TextEditingController cantidadController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarProductos();
  }

  @override
  void dispose() {
    cantidadController.dispose();
    super.dispose();
  }

  Future<void> cargarProductos() async {
    final data = await ApiService.obtenerProductos();
    if (!mounted) return;
    setState(() {
      productos = data;
      cargando = false;
    });
  }

  Future<void> escanearProducto() async {
    final id = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EscanerScreen()),
    );

    if (id == null) return;

    final producto = await ApiService.buscarProducto(id.toString());

    if (!mounted) return;

    if (producto != null) {
      setState(() {
        productoSeleccionado = producto["id_producto"].toString();

        productoEscaneado = producto;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Producto encontrado: ${producto["nombre"]}")),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Producto no encontrado")));
    }
  }

  Future<void> registrarMovimiento() async {
    if (productoSeleccionado == null ||
        cantidadController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    final ok = await ApiService.registrarMovimiento(
      idProducto: productoSeleccionado!,
      tipoMovimiento: tipoMovimiento,
      cantidad: cantidadController.text,
    );

    if (!mounted) return;

    if (ok) {
      cantidadController.clear();
      await cargarProductos();

      final producto = await ApiService.buscarProducto(productoSeleccionado!);

      setState(() {
        productoEscaneado = producto;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Movimiento registrado correctamente")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo registrar el movimiento")),
      );
    }
  }

  Color colorMovimiento() {
    switch (tipoMovimiento) {
      case "Entrada":
        return Colors.green;
      case "Salida":
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inventario"),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: escanearProducto,
          ),
        ],
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: cargarProductos,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.inventory_2, size: 30),
                              SizedBox(width: 10),
                              Text(
                                "Registrar movimiento",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          if (productoEscaneado != null) ...[
                            Card(
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    if (productoEscaneado!["imagen"] != null &&
                                        productoEscaneado!["imagen"]
                                            .toString()
                                            .isNotEmpty)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.network(
                                          "${ApiService.baseUrl}/${productoEscaneado!["imagen"]}",
                                          height: 180,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(
                                                Icons.image_not_supported,
                                                size: 100,
                                              ),
                                        ),
                                      )
                                    else
                                      const Icon(
                                        Icons.inventory_2,
                                        size: 100,
                                        color: Colors.grey,
                                      ),

                                    const SizedBox(height: 15),

                                    Text(
                                      productoEscaneado!["nombre"],
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),

                                    const SizedBox(height: 10),

                                    ListTile(
                                      leading: const Icon(Icons.category),
                                      title: const Text("Categoría"),
                                      subtitle: Text(
                                        productoEscaneado!["categoria"],
                                      ),
                                    ),

                                    ListTile(
                                      leading: const Icon(Icons.straighten),
                                      title: const Text("Talla"),
                                      subtitle: Text(
                                        productoEscaneado!["talla"],
                                      ),
                                    ),

                                    ListTile(
                                      leading: const Icon(Icons.palette),
                                      title: const Text("Color"),
                                      subtitle: Text(
                                        productoEscaneado!["color"],
                                      ),
                                    ),

                                    ListTile(
                                      leading: const Icon(Icons.attach_money),
                                      title: const Text("Precio"),
                                      subtitle: Text(
                                        "\$${productoEscaneado!["precio"]}",
                                      ),
                                    ),

                                    ListTile(
                                      leading: const Icon(Icons.inventory),
                                      title: const Text("Stock"),
                                      subtitle: Text(
                                        productoEscaneado!["stock"].toString(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),
                          ],
                          if (productoEscaneado == null)
                            DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                labelText: "Producto",
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.inventory),
                              ),
                              value: productoSeleccionado,
                              items: productos.map<DropdownMenuItem<String>>((
                                p,
                              ) {
                                return DropdownMenuItem(
                                  value: p["id_producto"].toString(),
                                  child: Text(
                                    "${p["nombre"]} (Stock: ${p["stock"]})",
                                  ),
                                );
                              }).toList(),
                              onChanged: (v) async {
                                if (v == null) return;

                                final producto =
                                    await ApiService.buscarProducto(v);

                                if (producto != null) {
                                  setState(() {
                                    productoSeleccionado = v;
                                    productoEscaneado = producto;
                                  });
                                }
                              },
                            ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: "Tipo de movimiento",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.swap_horiz),
                            ),
                            value: tipoMovimiento,
                            items: const [
                              DropdownMenuItem(
                                value: "Entrada",
                                child: Text("Entrada"),
                              ),
                              DropdownMenuItem(
                                value: "Salida",
                                child: Text("Salida"),
                              ),
                              DropdownMenuItem(
                                value: "Venta",
                                child: Text("Venta"),
                              ),
                            ],
                            onChanged: (v) =>
                                setState(() => tipoMovimiento = v!),
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Chip(
                              avatar: Icon(
                                Icons.circle,
                                color: colorMovimiento(),
                                size: 14,
                              ),
                              label: Text(tipoMovimiento),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: cantidadController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Cantidad",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.numbers),
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: registrarMovimiento,
                              icon: const Icon(Icons.save),
                              label: const Text("Registrar movimiento"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
