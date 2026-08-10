import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/catalogo.dart';
import '../services/sesion_usuario.dart';
import '../widgets/product_card.dart';
import 'agregar_producto_screen.dart';
import 'producto_detalle_screen.dart';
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
  String categoriaFiltro = "Todas";

  @override
  void initState() {
    super.initState();
    cargarProductos();
    buscarController.addListener(() => setState(() {}));
  }

  Future<void> cargarProductos() async {
    setState(() => cargando = true);
    final data = await ApiService.obtenerProductos();
    if (!mounted) return;
    setState(() {
      productos = data;
      cargando = false;
    });
  }

  List get _productosFiltrados {
    final texto = buscarController.text.trim().toLowerCase();
    return productos.where((p) {
      final coincideCategoria =
          categoriaFiltro == "Todas" || p["categoria"] == categoriaFiltro;
      final coincideTexto = texto.isEmpty ||
          (p["nombre"] ?? "").toString().toLowerCase().contains(texto) ||
          (p["sku"] ?? "").toString().toLowerCase().contains(texto);
      return coincideCategoria && coincideTexto;
    }).toList();
  }

  Future<void> _abrirDetalle(Map<String, dynamic> producto) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductoDetalleScreen(producto: producto),
      ),
    );
    cargarProductos();
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = _productosFiltrados;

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
              if (codigo == null) return;
              final producto = await ApiService.buscarProducto(
                codigo.toString(),
              );
              if (producto != null && mounted) {
                _abrirDetalle(producto);
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Producto no encontrado")),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ApiService.cerrarSesion();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (r) => false,
              );
            },
          ),
        ],
      ),
      floatingActionButton: !SesionUsuario.puede("gestionar_productos")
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                controller: buscarController,
                decoration: InputDecoration(
                  hintText: "Buscar por SKU o nombre...",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: ["Todas", ...Catalogo.categorias].map((c) {
                  final seleccionada = c == categoriaFiltro;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: seleccionada,
                      onSelected: (_) =>
                          setState(() => categoriaFiltro = c),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Inventario total • ${filtrados.length} productos",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: cargando
                  ? const Center(child: CircularProgressIndicator())
                  : filtrados.isEmpty
                      ? const Center(child: Text("No hay productos"))
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 4, bottom: 90),
                          itemCount: filtrados.length,
                          itemBuilder: (_, index) {
                            final p = filtrados[index];
                            return ProductCard(
                              producto: p,
                              onTap: () => _abrirDetalle(
                                Map<String, dynamic>.from(p),
                              ),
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
