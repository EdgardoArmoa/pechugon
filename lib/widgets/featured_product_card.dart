import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/screens/product_detail.dart';
import 'package:pechugon/services/cart_provider.dart';
import 'package:pechugon/services/get_products.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:pechugon/widgets/boton_agregar_wishlist.dart';
import 'package:provider/provider.dart';

class FeaturedProductCard extends StatefulWidget {
  const FeaturedProductCard({super.key});

  @override
  State<FeaturedProductCard> createState() => _FeaturedProductCardState();
}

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

class _FeaturedProductCardState extends State<FeaturedProductCard> {
  GetProdfeatured listProdDestacados = GetProdfeatured();

  // COLORES PASTELES
  Color pastelize(Color color) {
    HSLColor hsl = HSLColor.fromColor(color);
    return hsl.withSaturation(0.95).withLightness(0.92).toColor();
  }

  @override
  Widget build(BuildContext context) {
    int selectedQuantity = 1;
    // Crar la lista de colores pasteles
    List<Color> yellowTones =
        Colors.primaries
            .where((color) => HSLColor.fromColor(color).hue >= 40 && HSLColor.fromColor(color).hue <= 60) // Filtra tonos amarillos
            .map((color) => pastelize(color))
            .toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 0, 0, 0),
      height: 230.0,
      child: FutureBuilder<List<dynamic>>(
        future: listProdDestacados.getProducts(),
        builder: (context, featured) {
          if (featured.hasData) {
            if (featured.data!.isEmpty) {
              return const Center(child: Text("0 Productos Destacados"));
            }
            return ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: featured.data?.length,
              itemBuilder: (context, i) {
                final product = featured.data![i];
                return InkWell(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetail(data: product)));
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 150, // Ancho fijo para cada tarjeta
                        height: 170,
                        margin: const EdgeInsets.only(right: 16.0),
                        decoration: BoxDecoration(
                          color: yellowTones[i % yellowTones.length],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(0),
                            topRight: Radius.circular(20),
                            bottomLeft: Radius.circular(20),
                            bottomRight: Radius.circular(20),
                          ),
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: Stack(
                                children: <Widget>[
                                  AspectRatio(
                                    aspectRatio: 10 / 10, // Proporción para la imagen
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(10.0)),
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Image.network(
                                          featured.data![i]['images'][0]["src"],
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) {
                                            return const Center(child: Text('Error al cargar la imagen'));
                                          },
                                        ),
                                      ),
                                    ),
                                  ),

                                  Positioned(top: 8.0, right: 8.0, child: BotonAgregarWishList(product: product)),

                                  Positioned(
                                    bottom: 10,
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(16, 0, 0, 0),
                                      child: Text('₲${numberFormat(featured.data![i]['price'])}', style: TextStyle(fontSize: 13, color: Theme.of(context).hintColor)),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Consumer<CartProvider>(
                                      builder: (context, cart, _) {
                                        final agregado = cart.estaEnCarrito(product['id']);
                                        return IconButton(
                                          padding: EdgeInsets.zero,
                                          icon: Icon(agregado ? Icons.shopping_cart : Icons.shopping_cart_outlined, color: agregado ? AppColors.red : null),
                                          onPressed: () {
                                            cart.addToCart(product, selectedQuantity);
                                            // Mostrar el SnackBar después de agregar el producto
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(SnackBar(content: Text("${product['name']} añadido al carrito"), duration: const Duration(seconds: 2)));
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
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: 138,
                        child: Text(
                          featured.data![i]['name'],
                          style: GoogleFonts.quicksand(fontWeight: FontWeight.w600, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          } else if (featured.hasError) {
            return Center(child: Text(featured.error.toString()));
          } else {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }
        },
      ),
    );
  }
}
