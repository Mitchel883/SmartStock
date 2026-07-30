import 'package:flutter/material.dart';
import '../services/api_service.dart';

class EditarProductoScreen extends StatefulWidget {
  final Map<String, dynamic> producto;
  const EditarProductoScreen({super.key, required this.producto});

  @override
  State<EditarProductoScreen> createState() => _EditarProductoScreenState();
}

class _EditarProductoScreenState extends State<EditarProductoScreen> {
  final _formKey = GlobalKey<FormState>();

  final nombre = TextEditingController();
  final categoria = TextEditingController();
  final talla = TextEditingController();
  final color = TextEditingController();
  final precio = TextEditingController();
  final stock = TextEditingController();

  bool guardando = false;

  @override
  void initState() {
    super.initState();
    nombre.text = widget.producto['nombre'] ?? '';
    categoria.text = widget.producto['categoria'] ?? '';
    talla.text = widget.producto['talla'] ?? '';
    color.text = widget.producto['color'] ?? '';
    precio.text = widget.producto['precio'].toString();
    stock.text = widget.producto['stock'].toString();
  }

  Widget campo(
    TextEditingController c,
    String label,
    IconData icon, {
    TextInputType? type,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        keyboardType: type,
        validator: (v) =>
            v == null || v.trim().isEmpty ? "Campo obligatorio" : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  Future<void> guardar() async {
    // Actualiza el producto existente

    if (!_formKey.currentState!.validate()) return;
    setState(() => guardando = true);

    final ok = await ApiService.actualizarProducto(
      idProducto: widget.producto["id_producto"].toString(),
      nombre: nombre.text,
      categoria: categoria.text,
      talla: talla.text,
      color: color.text,
      precio: precio.text,
      stock: stock.text,
    );

    if (!mounted) return;
    setState(() => guardando = false);

    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No fue posible guardar el producto")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Editar producto")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.inventory_2, size: 72),
            const SizedBox(height: 20),
            campo(nombre, "Nombre", Icons.badge),
            campo(categoria, "Categoría", Icons.category),
            campo(talla, "Talla", Icons.straighten),
            campo(color, "Color", Icons.palette),
            campo(
              precio,
              "Precio",
              Icons.attach_money,
              type: TextInputType.number,
            ),
            campo(stock, "Stock", Icons.numbers, type: TextInputType.number),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: guardando ? null : guardar,
              icon: guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: const Text("Actualizar producto"),
            ),
          ],
        ),
      ),
    );
  }
}
