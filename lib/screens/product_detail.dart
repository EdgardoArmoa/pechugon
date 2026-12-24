import 'dart:math' as math;

import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/services/cart_provider.dart';
import 'package:pechugon/services/woocommerce_service.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:pechugon/widgets/floating_action_button.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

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

class ProductDetail extends StatefulWidget {
  const ProductDetail({super.key, this.data});
  // ignore: prefer_typing_uninitialized_variables
  final data;

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  final WooCommerceService wooCommerceService = WooCommerceService();
  final PageController _pageController = PageController();

  int _selectedQuantity = 1;
  int _currentIndex = 0;
  List<dynamic> _relatedProducts = [];
  bool _isLoadingRelated = false;

  List<String> get _images => [
    for (final img in (widget.data['images'] ?? []))
      if ((img['src'] ?? '').toString().isNotEmpty) img['src'].toString(),
  ];

  @override
  void initState() {
    super.initState();
    _fetchRelatedProducts();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchRelatedProducts() async {
    final ids = List<int>.from(widget.data['related_ids'] ?? []);
    if (ids.isEmpty) return;
    setState(() => _isLoadingRelated = true);
    try {
      final products = await wooCommerceService.getRelatedProducts(ids);
      if (mounted) setState(() => _relatedProducts = products);
    } finally {
      if (mounted) setState(() => _isLoadingRelated = false);
    }
  }

  void _selectImage(int index) {
    _pageController.animateToPage(index, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
  }

  void _addToCart() {
    Provider.of<CartProvider>(context, listen: false).addToCart(widget.data, _selectedQuantity);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${widget.data['name']} añadido al carrito"), duration: const Duration(seconds: 2)));
  }

  Future<void> _orderByWhatsApp() async {
    final mensaje = "Hola, estoy interesado en este producto: ${widget.data['name']}. Cantidad: $_selectedQuantity - Este sería el enlace al Producto: ${widget.data['permalink']}";
    final url = Uri.parse("https://wa.me/595961736520?text=${Uri.encodeComponent(mensaje)}");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo abrir WhatsApp')));
    }
  }

  void _showDetails() {
    final short = _plainDescription(widget.data['short_description']);
    final long = _plainDescription(widget.data['description']);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder:
          (context) => SizedBox(
            height: MediaQuery.of(context).size.height * 0.8,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Detalles', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 28)),
                    ],
                  ),
                  SelectableText([short, long].where((t) => t.isNotEmpty).join('\n\n')),
                ],
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder:
              (context, constraints) => ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Primera pantalla: imagen arriba y panel de compra abajo
                  SizedBox(height: math.max(constraints.maxHeight, 580), child: Column(children: [Expanded(child: _buildGallery()), _buildPanel()])),
                  // Al deslizar: productos relacionados
                  _buildRelated(),
                ],
              ),
        ),
      ),
      // Arriba a la derecha para no tapar los botones de compra
      floatingActionButton: Consumer<CartProvider>(
        builder:
            (context, cart, child) => Badge(isLabelVisible: cart.totalDistinctItems > 0, backgroundColor: Colors.amber, label: Text('${cart.totalDistinctItems}'), child: child),
        child: const NewFloatingActionButton(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
    );
  }

  Widget _buildGallery() {
    final images = _images;
    final top = MediaQuery.of(context).padding.top + kToolbarHeight;

    if (images.isEmpty) {
      return const Center(child: Icon(Icons.image_not_supported, size: 60, color: Colors.grey));
    }

    return Stack(
      children: [
        Positioned.fill(
          top: top,
          child: PageView.builder(
            controller: _pageController,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder:
                (context, i) => GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => FullScreenImage(image: images[i]))),
                  child: Image.network(images[i], fit: BoxFit.contain),
                ),
          ),
        ),
        // Miniaturas en columna a la derecha
        if (images.length > 1)
          Positioned(
            top: top + 40,
            bottom: 8,
            right: 10,
            width: 60,
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: images.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final selected = i == _currentIndex;
                return InkWell(
                  onTap: () => _selectImage(i),
                  child: Container(
                    height: 60,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(width: 2, color: selected ? AppColors.red : const Color(0xFFDBDBDB)),
                    ),
                    child: Opacity(opacity: selected ? 1 : 0.5, child: Image.network(images[i])),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildPanel() {
    final categories = widget.data['categories'] as List? ?? [];
    final price = (widget.data['price'] ?? '').toString();
    final regular = (widget.data['regular_price'] ?? '').toString();
    final onSale = widget.data['on_sale'] == true && regular.isNotEmpty && regular != price;
    final priceColor = onSale ? AppColors.red : Colors.black;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
      decoration: BoxDecoration(color: AppColors.yellowPastel, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Nombre, categoría y botón de detalles
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.data['name'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 22, height: 1.1, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      if (categories.isNotEmpty) Text(categories[0]['name'], style: const TextStyle(color: Color(0xFF5A5A5A))),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: _showDetails,
                tooltip: 'Ver detalles',
                style: IconButton.styleFrom(backgroundColor: AppColors.red),
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Precio y cantidad
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (onSale) Text('₲ ${numberFormat(regular)}', style: TextStyle(fontSize: 16, color: Theme.of(context).hintColor, decoration: TextDecoration.lineThrough)),
                  Text.rich(
                    TextSpan(
                      text: '₲ ',
                      style: TextStyle(fontSize: 20, color: priceColor),
                      children: [TextSpan(text: numberFormat(price), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600))],
                    ),
                  ),
                ],
              ),
              QuantityField(onQuantityChanged: (q) => setState(() => _selectedQuantity = q)),
            ],
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: _addToCart,
            style: TextButton.styleFrom(backgroundColor: AppColors.red, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(56), shape: shape),
            icon: const Icon(Icons.shopping_basket_outlined, size: 28),
            label: const Text('Añadir', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _orderByWhatsApp,
            style: ElevatedButton.styleFrom(elevation: 0, backgroundColor: Colors.green, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(52), shape: shape),
            icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 26),

            // Icon(Icons.whatshot_rounded, size: 26),
            label: const Text('Pedir por WhatsApp'),
          ),
        ],
      ),
    );
  }

  Widget _buildRelated() {
    if (!_isLoadingRelated && _relatedProducts.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 20, 10, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Productos similares', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 150,
            child:
                _isLoadingRelated
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _relatedProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 16),
                      itemBuilder: (context, i) {
                        final product = _relatedProducts[i];
                        final imgs = product['images'] as List? ?? [];
                        return InkWell(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetail(data: product))),
                          child: SizedBox(
                            width: 104,
                            child: Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child:
                                      imgs.isEmpty
                                          ? const SizedBox(width: 100, height: 100, child: Icon(Icons.image))
                                          : Image.network(imgs[0]['src'], width: 100, height: 100, fit: BoxFit.cover),
                                ),
                                const SizedBox(height: 8),
                                Text(product['name'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}

class QuantityField extends StatefulWidget {
  final Function(int) onQuantityChanged;

  const QuantityField({super.key, required this.onQuantityChanged});

  @override
  QuantityFieldState createState() => QuantityFieldState();
}

class QuantityFieldState extends State<QuantityField> {
  int _quantity = 1;

  void _change(int delta) {
    if (_quantity + delta < 1) return;
    setState(() => _quantity += delta);
    widget.onQuantityChanged(_quantity);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(onPressed: () => _change(-1), icon: const Icon(Icons.remove_circle_outline_rounded, size: 36)),
        SizedBox(width: 30, child: Center(child: Text('$_quantity', style: const TextStyle(fontSize: 20)))),
        IconButton(onPressed: () => _change(1), icon: const Icon(Icons.add_circle_outline_rounded, size: 36)),
      ],
    );
  }
}

// Imagen en pantalla completa
class FullScreenImage extends StatelessWidget {
  final String image;
  const FullScreenImage({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, actions: [IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => Navigator.pop(context))]),
      body: InteractiveViewer(minScale: 1, maxScale: 4, child: SizedBox.expand(child: Image.network(image, fit: BoxFit.contain))),
    );
  }
}

// Convierte la descripción HTML (incluidas tablas) a texto plano
String _plainDescription(dynamic raw) {
  final text = (raw ?? '').toString();
  return text
      .replaceAllMapped(RegExp(r'</t[dh]>\s*<t[dh][^>]*>', caseSensitive: false), (_) => ' | ')
      .replaceAllMapped(RegExp(r'</tr\s*>', caseSensitive: false), (_) => '\n')
      .replaceAllMapped(RegExp(r'<(br|/p|/div|/li)\s*/?>', caseSensitive: false), (_) => '\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}
