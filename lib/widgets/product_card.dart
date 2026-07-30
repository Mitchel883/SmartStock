import 'package:flutter/material.dart';
import '../screens/product_qr_screen.dart';

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> producto;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onBuy;

  const ProductCard({
    super.key,
    required this.producto,
    this.onEdit,
    this.onDelete,
    this.onBuy,
  });

  Color getStockColor(int stock) {
    if (stock <= 3) return Colors.red;
    if (stock <= 10) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final stock = int.tryParse(producto["stock"].toString()) ?? 0;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const CircleAvatar(radius: 24, child: Icon(Icons.inventory_2)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    producto["nombre"] ?? "",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (onBuy == null)
                  IconButton(
                    icon: const Icon(Icons.qr_code),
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
                if (onEdit != null || onDelete != null)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == "editar") {
                        onEdit?.call();
                      } else if (value == "eliminar") {
                        onDelete?.call();
                      }
                    },
                    itemBuilder: (_) => [
                      if (onEdit != null)
                        const PopupMenuItem(
                          value: "editar",
                          child: Text("Editar"),
                        ),
                      if (onDelete != null)
                        const PopupMenuItem(
                          value: "eliminar",
                          child: Text("Eliminar"),
                        ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Chip(label: Text(producto["categoria"] ?? "")),
                if (onBuy == null) ...[
                  const SizedBox(width: 8),
                  Chip(label: Text(producto["talla"] ?? "")),
                  const SizedBox(width: 8),
                  Chip(label: Text(producto["color"] ?? "")),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  "\$${producto["precio"]}",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: getStockColor(stock).withOpacity(.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "Stock: $stock",
                    style: TextStyle(
                      color: getStockColor(stock),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (onBuy != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onBuy,
                  child: const Text("Comprar"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
