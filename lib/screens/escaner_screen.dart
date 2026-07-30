import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class EscanerScreen extends StatefulWidget {
  const EscanerScreen({super.key});

  @override
  State<EscanerScreen> createState() => _EscanerScreenState();
}

class _EscanerScreenState extends State<EscanerScreen> {
  bool escaneado = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Escanear Código")),
      body: MobileScanner(
        onDetect: (capture) {
          if (escaneado) return;

          final barcode = capture.barcodes.first;

          if (barcode.rawValue != null) {
            escaneado = true;

            Navigator.pop(context, barcode.rawValue);
          }
        },
      ),
    );
  }
}
