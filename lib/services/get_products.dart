// Ajusta la ruta del import según dónde guardes woocommerce_service.dart
import 'woocommerce_service.dart';

// Todos los productos
class GetProductos {
  Future<List> getProducts() => WooCommerceService().getProducts(perPage: 20);
}

// Por categorías
class GetProdCategoria {
  Future<List> getProducts() => WooCommerceService().getProducts(category: 44);
}

// Productos destacados
class GetProdfeatured {
  Future<List> getProducts() =>
      WooCommerceService().getProducts(featured: true);
}

// Nombre de todas las categorías
class GetProdCategory {
  Future<List> getCategory() => WooCommerceService().getCategories();
}
