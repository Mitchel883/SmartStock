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

  Map<String, dynamic>? productoSeleccionado;
  String? idTallaSeleccionada;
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
        productoSeleccionado = producto;
        idTallaSeleccionada = null;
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

  List get _tallasDelProducto =>
      productoSeleccionado?["tallas"] is List
          ? productoSeleccionado!["tallas"]
          : [];

  Future<void> registrarMovimiento() async {
    if (idTallaSeleccionada == null ||
        cantidadController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    final ok = await ApiService.registrarMovimiento(
      idTalla: idTallaSeleccionada!,
      tipoMovimiento: tipoMovimiento,
      cantidad: cantidadController.text,
    );

    if (!mounted) return;

    if (ok) {
      cantidadController.clear();
      await cargarProductos();

      final producto = await ApiService.buscarProducto(
        productoSeleccionado!["id_producto"].toString(),
      );

      setState(() {
        productoSeleccionado = producto;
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
    return tipoMovimiento == "Entrada" ? Colors.green : Colors.orange;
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
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: "Producto",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.inventory),
                            ),
                            value: productoSeleccionado?["id_producto"]
                                .toString(),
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
                                  productoSeleccionado = producto;
                                  idTallaSeleccionada = null;
                                });
                              }
                            },
                          ),
                          if (productoSeleccionado != null) ...[
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                labelText: "Talla",
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.straighten),
                              ),
                              value: idTallaSeleccionada,
                              items: _tallasDelProducto
                                  .map<DropdownMenuItem<String>>((t) {
                                return DropdownMenuItem(
                                  value: t["id_talla"].toString(),
                                  child: Text(
                                    "${t["talla"]} (Stock: ${t["stock"]})",
                                  ),
                                );
                              }).toList(),
                              onChanged: (v) =>
                                  setState(() => idTallaSeleccionada = v),
                            ),
                          ],
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: "Tipo de movimiento",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.swap_horiz),
                            ),
                            value: tipoMovimiento,
                            // "Venta" no aparece aquí: la genera el cliente
                            // al comprar desde la pantalla de Productos.
                            items: const [
                              DropdownMenuItem(
                                value: "Entrada",
                                child: Text("Entrada"),
                              ),
                              DropdownMenuItem(
                                value: "Salida",
                                child: Text("Salida"),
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
