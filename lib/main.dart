import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/auth_provider.dart' show AuthProvider;
import 'package:pechugon/provider/notificaciones_provider.dart';
import 'package:pechugon/provider/payment_provider.dart';
import 'package:pechugon/provider/wishlist_provider.dart';
import 'package:pechugon/screens/cart.dart';
import 'package:pechugon/screens/home_screen.dart';
import 'package:pechugon/screens/list_product_all.dart';
import 'package:pechugon/screens/login.dart';
import 'package:pechugon/screens/my_acount.dart';
import 'package:pechugon/screens/notification_screen.dart';
import 'package:pechugon/screens/perfil_screen.dart';
import 'package:pechugon/screens/product_detail.dart';
import 'package:pechugon/screens/register_user.dart';
import 'package:pechugon/screens/salones_ventas.dart';
import 'package:pechugon/services/cart_provider.dart';
import 'package:pechugon/services/firebase_messaging_service.dart';
import 'package:pechugon/services/notificaction.dart';
import 'package:pechugon/splash_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.remove('bannerShown');
  // Inicializar el servicio de notificaciones
  FirebaseMessagingService messagingService = FirebaseMessagingService();
  await messagingService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => NotificacionesProvider()),
      ],
      child: const MyApp(),
    ),
  );
  NotifHelper.initNotif();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Material App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(iconTheme: IconThemeData(color: Colors.white), backgroundColor: Color.fromARGB(255, 253, 226, 229), elevation: 0.0),
      ),
      initialRoute: 'SplashScreen', // Pantalla inicial para verificar sesión
      routes: {
        'SplashScreen': (context) => const SplashScreen(),
        'CartScreenView': (context) => const CartScreenView(),
        'LoginScreen': (context) => const LoginScreen(),
        'RegisterScreen': (context) => const RegisterScreen(),
        'ProfileScreen': (context) => const ProfileScreen(),
        'MyAcount': (context) => const MyAcount(),
        'MyApp': (context) => const MyApp(),
        'NotificationScreen': (context) => const NotificationScreen(),
        'ProductDetail': (context) => const ProductDetail(),
        'HomeScreen': (context) => const HomeScreen(),
        'ListProductAll': (context) => const ListProductAll(),
        'SalonesScreen': (context) => SalonesScreen(),
      },
    );
  }
}
