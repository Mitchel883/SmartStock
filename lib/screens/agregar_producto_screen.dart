import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';

class AgregarProductoScreen extends StatefulWidget {
  const AgregarProductoScreen({super.key});

  @override
  State<AgregarProductoScreen> createState() => _AgregarProductoScreenState();
}

class _AgregarProductoScreenState extends State<AgregarProductoScreen> {
  final _formKey = GlobalKey<FormState>();

  final nombre = TextEditingController();
  final categoria = TextEditingController();
  final talla = TextEditingController();
  final color = TextEditingController();
  final precio = TextEditingController();
  final stock = TextEditingController();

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
    setState(() => guardando = true);

    final ok = await ApiService.agregarProducto(
      nombre: nombre.text,
      categoria: categoria.text,
      talla: talla.text,
      color: color.text,
      precio: precio.text,
      stock: stock.text,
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
            const Icon(Icons.inventory_2, size: 72),
            const SizedBox(height: 20),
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
              label: const Text("Guardar producto"),
            ),
          ],
        ),
      ),
    );
  }
}
