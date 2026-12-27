import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pechugon/screens/blog_screen.dart';
import 'package:pechugon/screens/home_screen.dart';
import 'package:pechugon/screens/login.dart';
import 'package:pechugon/screens/my_acount.dart';
import 'package:pechugon/screens/my_order.dart';
import 'package:pechugon/screens/register_user.dart';
import 'package:pechugon/screens/salones_ventas.dart';
import 'package:pechugon/services/logout_user.dart';
import 'package:pechugon/utils/colors.dart';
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
        final String? profileUrl = authProvider.imagenPerfil;
        final Uri? parsedUri = (profileUrl != null && profileUrl.isNotEmpty) ? Uri.tryParse(profileUrl) : null;
        final bool hasValidNetworkAvatar = parsedUri != null && parsedUri.hasScheme && (parsedUri.scheme == 'http' || parsedUri.scheme == 'https');

        final String userName = (authProvider.userName ?? '').trim();
        final String initials = userName.isNotEmpty ? userName.substring(0, userName.length >= 2 ? 2 : 1).toUpperCase() : 'U';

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
                        Container(
                          color: AppColors.yellow,
                          width: double.infinity,
                          // Deja espacio para la barra de estado
                          padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 20, 16, 16),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.red, width: 2)),
                                child: CircleAvatar(
                                  radius: 42,
                                  backgroundColor: isLoggedIn ? AppColors.red : Colors.transparent,
                                  backgroundImage: isLoggedIn && hasValidNetworkAvatar ? NetworkImage(profileUrl!) : null,
                                  child:
                                      !isLoggedIn
                                          ? ClipOval(child: Image.asset('assets/icono.png', width: 84, height: 84, fit: BoxFit.cover))
                                          : hasValidNetworkAvatar
                                          ? null
                                          : Text(initials, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isLoggedIn && userName.isNotEmpty ? userName : 'Pechugon',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                isLoggedIn ? (authProvider.userEmail ?? 'Sesión activa') : 'info@pechugon.com',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.black87, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        // Home
                        ListTile(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
                          },
                          leading: const Icon(Icons.store),
                          title: const Text('Home'),
                        ),

                        // Mi cuenta
                        ListTile(
                          onTap: () async {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => authProvider.token == null ? const LoginScreen() : const MyAcount()));
                          },
                          leading: const Icon(Icons.person_2_sharp),
                          title: const Text('Mi cuenta'),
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
                        // Mis Pedidos
                        ListTile(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const MyOrderScreen()));
                          },
                          leading: const Icon(Icons.receipt_long_outlined),
                          title: const Text('Mis Pedidos'),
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
                  // Versión de la App y créditos
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: IgnorePointer(
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text("Versión $appVersion", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              const SizedBox(height: 2),
                              const Text("Desarrollado en Flatzi Agencia", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 9)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
