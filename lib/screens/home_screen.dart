import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/auth_provider.dart';
import 'package:pechugon/provider/notificaciones_provider.dart';
import 'package:pechugon/screens/fetch_active_banner.dart';
import 'package:pechugon/screens/list_featured_products.dart';
import 'package:pechugon/screens/list_product_all.dart';
import 'package:pechugon/screens/show_promo_banner.dart';
import 'package:pechugon/services/cart_provider.dart';
import 'package:pechugon/services/get_products.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:pechugon/widgets/app_bar.dart';
import 'package:pechugon/widgets/app_drawer.dart';
import 'package:pechugon/widgets/brand_box.dart';
import 'package:pechugon/widgets/category_slider.dart';
import 'package:pechugon/widgets/featured_product_card.dart';
import 'package:pechugon/widgets/floating_action_button.dart';
import 'package:pechugon/widgets/last_product_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  @override
  void initState() {
    super.initState();

    // Verifica si hay un banner activo al iniciar
    _checkForPromoBanner();

    // NOTIFICACION Ejecutar después de que la UI termine de construirse
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notificacionesProvider = Provider.of<NotificacionesProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      if (authProvider.userId != null) {
        notificacionesProvider.obtenerNotificaciones(authProvider.userId!);
      }
    });
  }

  // POPUP BANNER
  void _checkForPromoBanner() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Solo restablecer si la app se ha reiniciado completamente
    bool bannerShown = prefs.getBool('bannerShown') ?? false;

    if (!bannerShown) {
      await Future.delayed(const Duration(seconds: 20));

      String? imagen = await fetchActiveBanner();
      if (imagen != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showPromoBanner(context, imagen);
          prefs.setBool('bannerShown', true); // Guarda que el banner ha sido mostrado
        });
      }
    }
  }

  // CONSULTA EXTERNA AL SERVICO API
  GetProdfeatured listProdDestacados = GetProdfeatured();
  GetProdCategory listCategory = GetProdCategory();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        extendBody: true,
        backgroundColor: AppColors.yellow,
        appBar: const NewAppBar(),
        drawer: const NewDrawer(),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(0),
            child: CustomScrollView(
              slivers: [
                // BANNE SLIDER
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                    child: SizedBox(
                      height: 150.0,
                      child: FutureBuilder<List<String>?>(
                        future: fetchShowSliders(),
                        builder: (context, featured) {
                          if (featured.hasData) {
                            if (featured.data!.isEmpty) {
                              return const Center(child: Text("0 Banners disponibles"));
                            }
                            return Container(
                              width: double.infinity,
                              color: Colors.transparent,
                              child: CarouselSlider.builder(
                                itemCount: featured.data!.length,
                                options: CarouselOptions(
                                  autoPlay: true,
                                  aspectRatio: 16 / 8,
                                  enlargeCenterPage: true,
                                  enlargeFactor: 0.2,
                                  // viewportFraction: 0.8,
                                ),
                                itemBuilder: (context, i, realIdx) {
                                  return InkWell(
                                    onTap: () {},
                                    child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(featured.data![i], fit: BoxFit.cover)),
                                  );
                                },
                              ),
                            );
                          } else if (featured.hasError) {
                            return Center(child: Text(featured.error.toString()));
                          } else {
                            return const Center(child: CircularProgressIndicator(color: Colors.amber));
                          }
                        },
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                    child: Align(alignment: Alignment.centerLeft, child: Text("Categorías", style: GoogleFonts.quicksand(fontSize: 18, fontWeight: FontWeight.w600))),
                  ),
                ),

                // CATEGORIAS DE PRODUCTOS
                SliverToBoxAdapter(
                  child: CategorySlider(
                    getCategory: listCategory.getCategory, // Pasar la función como parámetro
                  ),
                ),

                // PRODUCTOS DESTACADOS
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Destacados", style: GoogleFonts.quicksand(fontSize: 16, fontWeight: FontWeight.w600)),

                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FeaturedProducts())),
                          child: Text("Ver más", style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.gray)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: FeaturedProductCard()),

                // PRODUCTOS DESTACADOS
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(" Novedades", style: GoogleFonts.quicksand(fontSize: 16, fontWeight: FontWeight.w600)),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ListProductAll())),
                          child: Text("Ver más", style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.gray)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: LastProductCard()),

                // PREMIOS
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [Icon(Icons.emoji_events_outlined), Text(" Premios", style: GoogleFonts.quicksand(fontSize: 16, fontWeight: FontWeight.w600))],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: BrandBox()),
              ],
            ),
          ),
        ),

        // floatingActionButton: const NewFloatingActionButton(),
        floatingActionButton: Consumer<CartProvider>(
          builder:
              (context, cart, child) => Badge(isLabelVisible: cart.totalDistinctItems > 0, backgroundColor: Colors.amber, label: Text('${cart.totalDistinctItems}'), child: child),
          child: const NewFloatingActionButton(),
        ),
      ),
    );
  }
}
