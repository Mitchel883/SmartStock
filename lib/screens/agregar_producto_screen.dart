import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';
import '../widgets/stock_talla_editor.dart';

class AgregarProductoScreen extends StatefulWidget {
  const AgregarProductoScreen({super.key});

  @override
  State<AgregarProductoScreen> createState() => _AgregarProductoScreenState();
}

class _AgregarProductoScreenState extends State<AgregarProductoScreen> {
  final _formKey = GlobalKey<FormState>();

  final nombre = TextEditingController();
  final color = TextEditingController();
  final precio = TextEditingController();

  String? categoria;
  Map<String, int> stockPorTalla = {};

  bool guardando = false;

  File? imagenSeleccionada;
  final ImagePicker picker = ImagePicker();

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

  Future<void> seleccionarImagen() async {
    final XFile? imagen = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (imagen != null) {
      setState(() {
        imagenSeleccionada = File(imagen.path);
      });
    }
  }

  Future<void> guardar() async {
    if (!_formKey.currentState!.validate()) return;

    if (categoria == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Elige una categoría")),
      );
      return;
    }

    final tallasConStock = Map<String, int>.from(stockPorTalla)
      ..removeWhere((_, v) => v <= 0);

    if (tallasConStock.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Agrega stock en al menos una talla")),
      );
      return;
    }

    setState(() => guardando = true);

    final ok = await ApiService.agregarProducto(
      nombre: nombre.text,
      categoria: categoria!,
      color: color.text,
      precio: precio.text,
      tallas: tallasConStock,
      imagen: imagenSeleccionada,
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
      appBar: AppBar(title: const Text("Agregar producto")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: GestureDetector(
                onTap: seleccionarImagen,
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: imagenSeleccionada != null
                      ? FileImage(imagenSeleccionada!)
                      : null,
                  child: imagenSeleccionada == null
                      ? const Icon(Icons.camera_alt, size: 40)
                      : null,
                ),
              ),
            ),

            const SizedBox(height: 10),

            TextButton.icon(
              onPressed: seleccionarImagen,
              icon: const Icon(Icons.photo),
              label: const Text("Seleccionar imagen"),
            ),

            const SizedBox(height: 20),
            campo(nombre, "Nombre", Icons.badge),

            const Text(
              "Categoría",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            CategoriaSelector(
              categoriaSeleccionada: categoria,
              onChanged: (c) => setState(() {
                categoria = c;
                // Al cambiar de categoría cambian las tallas válidas
                stockPorTalla = {};
              }),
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

            if (categoria != null) ...[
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
                    categoria: categoria!,
                    stockPorTalla: stockPorTalla,
                    onChanged: (m) => setState(() => stockPorTalla = m),
                  ),
                ),
              ),
            ],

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
              label: const Text("Guardar producto"),
            ),
          ],
        ),
      ),
    );
  }
}
