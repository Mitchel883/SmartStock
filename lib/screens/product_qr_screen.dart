import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ProductQrScreen extends StatelessWidget {
  final String idProducto;
  const ProductQrScreen({super.key, required this.idProducto});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR del producto')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
                QrImageView(
              data: idProducto,
              version: QrVersions.auto,
              size: 240.0,
            ),
            const SizedBox(height: 16),
            Text('ID: $idProducto', style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
