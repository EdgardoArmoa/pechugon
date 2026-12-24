import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/notificaciones_provider.dart';
import 'package:pechugon/services/woocommerce_service.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';
import '../screens/product_detail.dart' show ProductDetail;

class NewAppBar extends StatelessWidget implements PreferredSizeWidget {
  const NewAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return AppBar(
      iconTheme: const IconThemeData(color: Color.fromARGB(255, 203, 53, 56)),
      elevation: 0.0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 80,
      actions: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
          child: ClipOval(
            child: Container(
              width: 44,
              height: 44,
              color: const Color.fromARGB(71, 255, 255, 255),
              child: IconButton(
                icon: const Icon(Icons.search, size: 30),
                onPressed: () {
                  showDialog(context: context, builder: (context) => const ProductSearchDialog());
                },
              ),
            ),
          ),
        ),
        authProvider.userName != null
            ? Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.red, width: 2)),
                    child: CircleAvatar(
                      backgroundColor: const Color.fromARGB(255, 203, 53, 56),
                      backgroundImage:
                          (authProvider.imagenPerfil != null && authProvider.imagenPerfil!.isNotEmpty && Uri.tryParse(authProvider.imagenPerfil!)?.hasAbsolutePath == true)
                              ? NetworkImage(authProvider.imagenPerfil!)
                              : null,
                      child:
                          (authProvider.imagenPerfil == null || authProvider.imagenPerfil!.isEmpty || Uri.tryParse(authProvider.imagenPerfil!)?.hasAbsolutePath == false)
                              ? Text(authProvider.userName!.substring(0, 2).toUpperCase(), style: const TextStyle(color: Colors.white))
                              : null,
                    ),
                  ),
                  Positioned(
                    bottom: -5,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      child: Consumer<NotificacionesProvider>(
                        builder: (context, notificacionesProvider, child) {
                          return Text('${notificacionesProvider.totalNoLeidas}', style: const TextStyle(color: Colors.white, fontSize: 10));
                        },
                      ),
                    ),
                  ),
                ],
              ),
            )
            : const SizedBox(width: 0),
      ],
      leading: Builder(
        builder: (context) {
          return InkWell(onTap: () => Scaffold.of(context).openDrawer(), child: const Padding(padding: EdgeInsets.all(8.0), child: Icon(Icons.sort, size: 36.0)));
        },
      ),
      centerTitle: true,
      title: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Image.asset('assets/logo.png', scale: 5.0)]),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(80.0);
}

class ProductSearchDialog extends StatefulWidget {
  const ProductSearchDialog({super.key});

  @override
  State<ProductSearchDialog> createState() => _ProductSearchDialogState();
}

class _ProductSearchDialogState extends State<ProductSearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  final WooCommerceService _wooService = WooCommerceService();
  List<dynamic> _products = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      if (!mounted) return;
      setState(() {
        _products = [];
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final data = await _wooService.getProducts(search: query.trim(), perPage: 6);
      if (!mounted) return;
      setState(() {
        _products = data;
      });
    } catch (error) {
      debugPrint('Error al buscar productos: $error');
      if (!mounted) return;
      setState(() {
        _products = [];
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(0.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Buscar productos...",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30.0)),
                    enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.grey), borderRadius: BorderRadius.circular(30.0)),
                    focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.amber, width: 2.0), borderRadius: BorderRadius.circular(30.0)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _products = [];
                          _isLoading = false;
                        });
                      },
                    ),
                  ),
                  onChanged: (value) {
                    if (value.isEmpty) {
                      setState(() {
                        _products = [];
                        _isLoading = false;
                      });
                      return;
                    }
                    searchProducts(value);
                  },
                ),
                const SizedBox(height: 0.0),
                _isLoading
                    ? const Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator())
                    : _searchController.text.isEmpty
                    ? const SizedBox()
                    : _products.isEmpty
                    ? const Padding(padding: EdgeInsets.all(16.0), child: Center(child: Text("No se encontraron productos.")))
                    : LimitedBox(
                      maxHeight: 290,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _products.length > 6 ? 6 : _products.length,
                        itemBuilder: (context, index) {
                          final product = _products[index];
                          final images = product['images'] as List<dynamic>?;
                          final imageUrl = (images != null && images.isNotEmpty) ? images[0]['src'] as String : 'https://via.placeholder.com/50';
                          return ListTile(
                            leading: ClipRRect(borderRadius: BorderRadius.circular(10.0), child: Image.network(imageUrl, width: 50, height: 50, fit: BoxFit.cover)),
                            title: Text('${product['name'] ?? ''}', style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                            subtitle: Text("₲. ${product['price'] ?? ''}", style: const TextStyle(fontWeight: FontWeight.bold)),
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetail(data: product)));
                            },
                          );
                        },
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
