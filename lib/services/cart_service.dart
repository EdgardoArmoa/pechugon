class CartService {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance; // Retorna siempre la misma instancia

  CartService._internal(); // Constructor interno para singleton

  final List<Map<String, dynamic>> _cartItems =
      []; // Lista de productos en el carrito

  List<Map<String, dynamic>> get cartItems =>
      _cartItems; // Obtener los productos en el carrito

  void addToCart(Map<String, dynamic> product, int quantity) {
    final existingProduct = _cartItems.firstWhere(
      (item) => item['id'] == product['id'],
      orElse: () => {},
    );

    if (existingProduct.isNotEmpty) {
      existingProduct['quantity'] += quantity;
    } else {
      _cartItems.add({
        'id': product['id'],
        'name': product['name'],
        'price': product['price'],
        'image': product['images'][0]['src'],
        'quantity': quantity,
      });
    }
  }
}
