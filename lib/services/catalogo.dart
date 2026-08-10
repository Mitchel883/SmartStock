// ============================================================
// catalogo.dart
// Espejo de smartstock_api/catalogo.php. Debe tener EXACTAMENTE
// las mismas categorías y tallas por categoría — el servidor
// valida con su copia, esta solo arma los botones/chips.
// ============================================================

class Catalogo {
  static const Map<String, List<String>> categoriasTallas = {
    "Camisas": ["XS", "S", "M", "L", "XL", "XXL"],
    "Playeras": ["XS", "S", "M", "L", "XL", "XXL"],
    "Pantalones": ["XS", "S", "M", "L", "XL", "XXL"],
    "Vestidos": ["XS", "S", "M", "L", "XL", "XXL"],
    "Ropa Exterior": ["XS", "S", "M", "L", "XL", "XXL"],
    "Calzado": ["22", "23", "24", "25", "26", "27", "28"],
    "Accesorios": ["Única"],
  };

  static List<String> get categorias => categoriasTallas.keys.toList();

  static List<String> tallasPara(String categoria) =>
      categoriasTallas[categoria] ?? const [];
}
