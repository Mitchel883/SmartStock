import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/stock_talla_editor.dart';

class EditarProductoScreen extends StatefulWidget {
  final Map<String, dynamic> producto;
  const EditarProductoScreen({super.key, required this.producto});

  @override
  State<EditarProductoScreen> createState() => _EditarProductoScreenState();
}

class _EditarProductoScreenState extends State<EditarProductoScreen> {
  final _formKey = GlobalKey<FormState>();

  final nombre = TextEditingController();
  final color = TextEditingController();
  final precio = TextEditingController();

  String? categoria;
  Map<String, int> stockPorTalla = {};

  bool guardando = false;

  @override
  void initState() {
    super.initState();
    nombre.text = widget.producto['nombre'] ?? '';
    categoria = widget.producto['categoria'];
    color.text = widget.producto['color'] ?? '';
    precio.text = widget.producto['precio'].toString();

    final tallas = widget.producto['tallas'];
    if (tallas is List) {
      for (final t in tallas) {
        stockPorTalla[t['talla'].toString()] =
            int.tryParse(t['stock'].toString()) ?? 0;
      }
    }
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
    if (!_formKey.currentState!.validate()) return;
    if (categoria == null) return;

    setState(() => guardando = true);

    final ok = await ApiService.actualizarProducto(
      idProducto: widget.producto["id_producto"].toString(),
      nombre: nombre.text,
      categoria: categoria!,
      color: color.text,
      precio: precio.text,
      tallas: stockPorTalla,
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
    final sku = widget.producto['sku'];

    return Scaffold(
      appBar: AppBar(title: const Text("Editar producto")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (sku != null) ...[
              Chip(label: Text("SKU: $sku")),
              const SizedBox(height: 16),
            ],
            campo(nombre, "Nombre", Icons.badge),

            const Text(
              "Categoría",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              categoria ?? '',
              style: const TextStyle(fontSize: 16),
            ),
            const Text(
              "La categoría no se puede cambiar aquí (cambiaría qué tallas "
              "aplican). Si necesitas moverlo de categoría, elimínalo y "
              "créalo de nuevo.",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),

            const SizedBox(height: 20),
            campo(color, "Color", Icons.palette),
            campo(
              precio,
              "Precio",
              Icons.attach_money,
              type: TextInputType.number,
            ),

            const SizedBox(height: 12),
            const Text(
              "Stock por talla",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: StockPorTallaEditor(
                  categoria: categoria ?? '',
                  stockPorTalla: stockPorTalla,
                  onChanged: (m) => setState(() => stockPorTalla = m),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Los cambios de stock aquí quedan registrados en el "
              "historial de movimientos (Entrada/Salida) a tu nombre.",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),

            const SizedBox(height: 24),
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
