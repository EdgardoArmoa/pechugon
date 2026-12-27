import 'package:material_ui/material_ui.dart';

class CartProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _cartItems = []; // Lista de productos en el carrito

  int get totalDistinctItems => _cartItems.length;

  List<Map<String, dynamic>> get cartItems => _cartItems;

  // Indica si un producto ya está en el carrito
  bool estaEnCarrito(dynamic id) => _cartItems.any((item) => item['id'] == id);

  void addToCart(Map<String, dynamic> product, int quantity) {
    final existingProductIndex = _cartItems.indexWhere((item) => item['id'] == product['id']);

    if (existingProductIndex != -1) {
      _cartItems[existingProductIndex]['quantity'] += quantity;

      // Elimina el producto si la cantidad es <= 0
      if (_cartItems[existingProductIndex]['quantity'] <= 0) {
        _cartItems.removeAt(existingProductIndex);
      }
    } else if (quantity > 0) {
      _cartItems.add({
        'id': product['id'],
        'name': product['name'],
        'price': product['price'],
        'image': (product['images']?.isNotEmpty == true) ? product['images'][0]['src'] : 'https://via.placeholder.com/150', // Imagen por defecto
        'quantity': quantity,
      });
    }

    notifyListeners(); // Notifica a los widgets dependientes
  }

  void removeFromCart(Map<String, dynamic> product) {
    _cartItems.removeWhere((item) => item['id'] == product['id']);
    notifyListeners(); // Notifica a los widgets dependientes que hubo un cambio
  }

  // Nueva función para vaciar el carrito
  void clearCart() {
    _cartItems.clear(); // Vacía la lista del carrito
    notifyListeners(); // Notifica a los widgets que dependan del carrito
  }
}
