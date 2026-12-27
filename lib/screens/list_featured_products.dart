import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/wishlist_provider.dart';
import 'package:pechugon/screens/product_detail.dart';
import 'package:pechugon/services/api_service.dart';
import 'package:pechugon/services/cart_provider.dart';
import 'package:pechugon/services/woocommerce_service.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:pechugon/widgets/boton_agregar_wishlist.dart';
import 'package:pechugon/widgets/floating_action_button.dart';
import 'package:provider/provider.dart' show Consumer, Provider;

import '../provider/auth_provider.dart';

class FeaturedProducts extends StatefulWidget {
  const FeaturedProducts({super.key});

  @override
  State<FeaturedProducts> createState() => _FeaturedProductsState();
}

class _FeaturedProductsState extends State<FeaturedProducts> {
  final WooCommerceService _wooService = WooCommerceService();

  String numberFormat(String x) {
    List<String> parts = x.toString().split('.');
    RegExp re = RegExp(r'\B(?=(\d{3})+(?!\d))');
    parts[0] = parts[0].replaceAll(re, '.');
    if (parts.length == 1) {
      parts.add('');
    } else {
      parts[1] = parts[1].padRight(2, '0').substring(0, 2);
    }
    return parts.join('');
  }

  // Paginación Inicio
  final ScrollController _scrollController = ScrollController();
  final List<dynamic> _products = [];
  bool _isLoading = false;
  int _currentPage = 1;
  final int _perPage = 10;
  bool _hasMoreProducts = true;

  @override
  void initState() {
    super.initState();

    _fetchProducts(); // Cargar la primera página de productos
    _scrollController.addListener(_onScroll); // Escuchar el desplazamiento

    // Lista de deseos Nuevo
    final wishlistProvider = Provider.of<WishlistProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    ApiService()
        .fetchWishlistId(context)
        .then((wishlistId) {
          wishlistProvider.fetchWishlistFromServer(authProvider.token!);
        })
        .catchError((error) {
          // print('Error al cargar la lista de deseos: $error');
        });
  }

  @override
  void dispose() {
    _scrollController.dispose(); // Liberar el controlador cuando no se necesite
    super.dispose();
  }

  Future<void> _refreshProducts() async {
    await _fetchProducts(refresh: true);
  }

  Future<void> _fetchProducts({bool refresh = false}) async {
    if (!refresh && (_isLoading || !_hasMoreProducts)) {
      return;
    }

    setState(() {
      _isLoading = true;
      if (refresh) {
        _currentPage = 1;
        _hasMoreProducts = true;
      }
    });

    try {
      final List<dynamic> data = await _wooService.getFeaturedProducts(page: _currentPage, perPage: _perPage);

      if (!mounted) return;
      setState(() {
        if (refresh) {
          _products.clear();
        }
        _products.addAll(data);
        _isLoading = false;
        _currentPage++;
        if (data.length < _perPage) {
          _hasMoreProducts = false;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _fetchProducts(); // Cargar más productos cuando el usuario llegue al final
    }
  }

  // Botón blanco translúcido pegado a una esquina de la tarjeta
  Widget _cornerButton({required BorderRadius radius, required Widget child}) {
    return Container(
      width: 50,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: const Color.fromARGB(166, 255, 255, 255), borderRadius: radius),
      child: child,
    );
  }

  void _addToCart(Map<String, dynamic> product) {
    Provider.of<CartProvider>(context, listen: false).addToCart(product, 1);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${product['name']} añadido al carrito"), duration: const Duration(seconds: 2)));
  }

  Widget _buildCard(Map<String, dynamic> product, int index) {
    final images = product['images'] as List? ?? [];
    final categories = product['categories'] as List? ?? [];
    final String price = (product['price'] ?? '').toString();
    final String regular = (product['regular_price'] ?? '').toString();
    final bool onSale = product['on_sale'] == true && regular.isNotEmpty && regular != price;
    const corner = Radius.circular(20);

    return Padding(
      padding: const EdgeInsets.all(5),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetail(data: product))),
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(color: getSequentialColor(index), borderRadius: BorderRadius.circular(20)),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // IMAGEN
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: images.isEmpty ? const Icon(Icons.image_not_supported, color: Colors.grey) : Image.network(images[0]['src'], fit: BoxFit.cover),
                        ),
                      ),
                    ),

                    // CATEGORIA, TITULO Y PRECIO
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            child: Text(
                              product['name'] ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87, height: 1.1),
                            ),
                          ),
                          Text(
                            categories.isEmpty ? '' : categories[0]['name'].toString().replaceAll('&amp;', '&'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, height: 1.1, color: Colors.black54),
                          ),

                          SizedBox(height: 6),

                          // Espacio reservado aunque no haya oferta
                          SizedBox(
                            height: 16,
                            child:
                                onSale
                                    ? Text("₲${numberFormat(regular)}", style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor, decoration: TextDecoration.lineThrough))
                                    : null,
                          ),
                          Text("₲${numberFormat(price)}", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: onSale ? Colors.red : Colors.black)),
                        ],
                      ),
                    ),
                  ],
                ),
                // FAVORITOS
                Positioned(
                  top: 0,
                  left: 0,
                  child: _cornerButton(radius: const BorderRadius.only(topLeft: corner, bottomRight: corner), child: BotonAgregarWishList(product: product)),
                ),
                // CARRITO
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: _cornerButton(
                    radius: const BorderRadius.only(topLeft: corner, bottomRight: corner),
                    child: Consumer<CartProvider>(
                      builder: (context, cart, _) {
                        final agregado = cart.estaEnCarrito(product['id']);
                        return IconButton(
                          onPressed: () => _addToCart(product),
                          icon: Icon(agregado ? Icons.shopping_cart : Icons.shopping_cart_outlined, size: 26, color: agregado ? AppColors.red : null),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const yellow = Color.fromARGB(255, 245, 216, 41);

    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: yellow,
        appBar: AppBar(
          backgroundColor: yellow,
          surfaceTintColor: Colors.transparent,
          iconTheme: const IconThemeData(color: Colors.black),
          title: const Text("Productos Destacados"),
        ),
        body: Container(
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(top: Radius.circular(20)), color: Colors.white),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
            child: RefreshIndicator(
              color: yellow,
              onRefresh: _refreshProducts,
              child:
                  _products.isEmpty && _isLoading
                      ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: const [SizedBox(height: 220), Center(child: CircularProgressIndicator(color: yellow))])
                      : _products.isEmpty
                      ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: const [SizedBox(height: 220), Center(child: Text("No hay productos disponibles"))])
                      : CustomScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisExtent: 310),
                            delegate: SliverChildBuilderDelegate((context, index) => _buildCard(_products[index], index), childCount: _products.length),
                          ),
                          if (_isLoading && _products.isNotEmpty)
                            const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Center(child: CircularProgressIndicator(color: yellow)))),
                        ],
                      ),
            ),
          ),
        ),
        floatingActionButton: Consumer<CartProvider>(
          builder:
              (context, cart, child) => Badge(isLabelVisible: cart.totalDistinctItems > 0, backgroundColor: Colors.red, label: Text('${cart.totalDistinctItems}'), child: child),
          child: const NewFloatingActionButton(),
        ),
      ),
    );
  }
}
