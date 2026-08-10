import 'package:flutter/material.dart';
import '../services/catalogo.dart';

/// Selector de categoría estandarizada, como chips.
class CategoriaSelector extends StatelessWidget {
  final String? categoriaSeleccionada;
  final ValueChanged<String> onChanged;

  const CategoriaSelector({
    super.key,
    required this.categoriaSeleccionada,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: Catalogo.categorias.map((c) {
        final seleccionada = c == categoriaSeleccionada;
        return ChoiceChip(
          label: Text(c),
          selected: seleccionada,
          onSelected: (_) => onChanged(c),
        );
      }).toList(),
    );
  }
}

/// Editor de stock por talla: una vez elegida la categoría, muestra
/// las tallas válidas de esa categoría con un stepper +/- para cada
/// una, como el diseño de referencia ("Stock by Size").
class StockPorTallaEditor extends StatelessWidget {
  final String categoria;
  final Map<String, int> stockPorTalla;
  final ValueChanged<Map<String, int>> onChanged;

  const StockPorTallaEditor({
    super.key,
    required this.categoria,
    required this.stockPorTalla,
    required this.onChanged,
  });

  void _actualizar(String talla, int nuevoValor) {
    final copia = Map<String, int>.from(stockPorTalla);
    copia[talla] = nuevoValor < 0 ? 0 : nuevoValor;
    onChanged(copia);
  }

  @override
  Widget build(BuildContext context) {
    final tallas = Catalogo.tallasPara(categoria);

    if (tallas.isEmpty) {
      return const Text(
        "Selecciona una categoría para elegir tallas",
        style: TextStyle(color: Colors.grey),
      );
    }

    return Column(
      children: tallas.map((talla) {
        final stock = stockPorTalla[talla] ?? 0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                child: Text(
                  talla,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () => _actualizar(talla, stock - 1),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  "$stock",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => _actualizar(talla, stock + 1),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
