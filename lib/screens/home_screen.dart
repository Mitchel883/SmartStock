import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/product_card.dart';
import '../widgets/search_box.dart';
import 'agregar_producto_screen.dart';
import 'editar_producto_screen.dart';
import 'escaner_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final String rol;

  const HomeScreen({super.key, required this.rol});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final buscarController = TextEditingController();

  List productos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarProductos();
  }

  Future<void> cargarProductos() async {
    final data = await ApiService.obtenerProductos();
    setState(() {
      productos = data;
      cargando = false;
    });
  }

  Future<void> buscarProducto() async {
    if (buscarController.text.trim().isEmpty) {
      cargarProductos();
      return;
    }

    final producto = await ApiService.buscarProducto(buscarController.text);

    setState(() {
      if (producto != null) {
        productos = [producto];
      } else {
        productos = [];
      }
    });
  }

  Future<void> eliminar(Map<String, dynamic> producto) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar producto"),
        content: Text("¿Eliminar ${producto["nombre"]}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final eliminado = await ApiService.eliminarProducto(
      producto["id_producto"].toString(),
    );

    if (eliminado) {
      cargarProductos();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Producto eliminado")));
      }
    }
  }

  Future<void> comprarProducto(Map<String, dynamic> producto) async {
    final stock = int.tryParse(producto["stock"].toString()) ?? 0;
    final cantidadController = TextEditingController();

    final cantidad = await showDialog<int>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Comprar producto"),
        content: TextField(
          controller: cantidadController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Cantidad",
            hintText: "Ingresa la cantidad a comprar",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () {
              final cantidad = int.tryParse(cantidadController.text);
              if (cantidad == null || cantidad <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("La cantidad debe ser mayor a cero"),
                  ),
                );
                return;
              }
              if (cantidad > stock) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("No puedes comprar más del stock disponible"),
                  ),
                );
                return;
              }
              Navigator.pop(context, cantidad);
            },
            child: const Text("Comprar"),
          ),
        ],
      ),
    );

    if (cantidad == null) return;

    final comprado = await ApiService.registrarMovimiento(
      idProducto: producto["id_producto"].toString(),
      tipoMovimiento: "Salida",
      cantidad: cantidad.toString(),
    );

    if (comprado) {
      await cargarProductos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Compra realizada correctamente")),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No se pudo completar la compra")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Productos • ${widget.rol}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () async {
              final codigo = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EscanerScreen()),
              );
              if (codigo != null) {
                buscarController.text = codigo.toString();
                buscarProducto();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (r) => false,
              );
            },
          ),
        ],
      ),
      floatingActionButton: widget.rol == "Cliente"
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                final r = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AgregarProductoScreen(),
                  ),
                );
                if (r == true) cargarProductos();
              },
              icon: const Icon(Icons.add),
              label: const Text("Agregar"),
            ),
      body: RefreshIndicator(
        onRefresh: cargarProductos,
        child: Column(
          children: [
            SearchBox(
              controller: buscarController,
              hint: "Buscar por ID de producto (o escanear QR)",
              onSearch: buscarProducto,
            ),
            Expanded(
              child: cargando
                  ? const Center(child: CircularProgressIndicator())
                  : productos.isEmpty
                  ? const Center(child: Text("No hay productos"))
                  : ListView.builder(
                      itemCount: productos.length,
                      itemBuilder: (_, index) {
                        final p = productos[index];
                        return ProductCard(
                          producto: p,
                          onEdit: widget.rol == "Cliente"
                              ? null
                              : () async {
                                  final r = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EditarProductoScreen(producto: p),
                                    ),
                                  );
                                  if (r == true) cargarProductos();
                                },
                          onDelete: widget.rol == "Administrador"
                              ? () => eliminar(p)
                              : null,
                          onBuy: widget.rol == "Cliente"
                              ? () => comprarProducto(p)
                              : null,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
