import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pechugon/screens/blog_screen.dart';
import 'package:pechugon/screens/cart.dart';
import 'package:pechugon/screens/home_screen.dart';
import 'package:pechugon/screens/login.dart';
import 'package:pechugon/screens/my_acount.dart';
import 'package:pechugon/screens/register_user.dart';
import 'package:pechugon/screens/salones_ventas.dart';
import 'package:pechugon/services/logout_user.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';
import '../screens/wishlist_screen.dart';

class NewDrawer extends StatefulWidget {
  const NewDrawer({super.key});

  @override
  State<NewDrawer> createState() => _NewDrawerState();
}

class _NewDrawerState extends State<NewDrawer> {
  String appVersion = "Cargando...";
  @override
  void initState() {
    super.initState();
    _getAppVersion();
    // verificarPerfilUsuario(context);
  }

  Future<void> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      appVersion = packageInfo.version;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        bool isLoggedIn = authProvider.token != null;
        return Drawer(
          child: Stack(
            children: [
              Positioned.fill(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: <Widget>[
                    UserAccountsDrawerHeader(
                      accountName: const Text("Pechugon", style: TextStyle(color: Colors.black87)),
                      accountEmail: const Text('info@pechugon.com', style: TextStyle(color: Colors.black87)),
                      currentAccountPicture: CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.transparent,
                        child: ClipOval(child: Image.asset('assets/icono.png', width: 60, height: 60, fit: BoxFit.cover)),
                      ),
                      decoration: const BoxDecoration(color: Color.fromARGB(255, 245, 216, 41)),
                    ),
                    // Home
                    ListTile(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
                      },
                      leading: const Icon(Icons.store),
                      title: const Text('Home'),
                    ),

                    ListTile(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => BlogScreen()));
                      },
                      leading: const Icon(Icons.newspaper),
                      title: const Text('Noticias'),
                    ),

                    ListTile(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => SalonesScreen()));
                      },
                      leading: const Icon(Icons.store),
                      title: const Text('Salones de ventas'),
                    ),
                    // Lista de deseos
                    ListTile(
                      onTap: () async {
                        if (authProvider.token == null) {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                        } else {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const WishlistScreen()));
                        }
                      },
                      leading: const Icon(Icons.favorite),
                      title: const Text('Lista de deseos'),
                    ),
                    // Tienda
                    ListTile(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreenView()));
                      },
                      leading: const Icon(Icons.shopping_cart),
                      title: const Text('Mi carrito'),
                    ),
                    // Mi cuenta
                    ListTile(
                      onTap: () async {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => authProvider.token == null ? const LoginScreen() : const MyAcount()));
                      },
                      leading: const Icon(Icons.person_2_sharp),
                      title: const Text('Mi cuenta'),
                    ),
                    // Registro de Usuario
                    if (authProvider.token == null) ...[
                      ListTile(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen()));
                        },
                        leading: const Icon(Icons.app_registration),
                        title: const Text('Registro de Usuario'),
                      ),
                    ] else ...[
                      const SizedBox.shrink(),
                    ],
                    // Cerrar/Iniciar sesión
                    ListTile(
                      onTap: () async {
                        if (authProvider.token == null) {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                        } else {
                          await logoutUser(context);
                        }
                      },
                      leading: Icon(isLoggedIn ? Icons.logout : Icons.login),
                      title: Text(isLoggedIn ? 'Cerrar sesión' : 'Iniciar sesión'),
                    ),
                    ListTile(onTap: () => exit(0), leading: const Icon(Icons.exit_to_app), title: const Text('Salir')),
                  ],
                ),
              ),

              // Version del la App
              Align(
                alignment: Alignment.bottomCenter,
                child: IgnorePointer(
                  child: Padding(padding: const EdgeInsets.only(bottom: 18), child: Text("Versión $appVersion", style: const TextStyle(color: Colors.grey, fontSize: 12))),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
