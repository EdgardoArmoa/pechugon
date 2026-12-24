import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/auth_provider.dart';
import 'package:pechugon/screens/home_screen.dart';
import 'package:pechugon/screens/login.dart';
import 'package:pechugon/services/version.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  late Connectivity _connectivity;
  bool _isChecking = true; // Estado para controlar el chequeo de conectividad

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      var connectivityResult = await _connectivity.checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        _checkConnectivityAndSession();
      } else {
        checkForUpdate(context);
      }
    });
  }

  //Verificador de version
  Future<void> checkForUpdate(BuildContext context) async {
    final currentVersion = await getAppVersion();
    final latestData = await getLatestVersion();
    final latestVersion =
        (latestData['latest_version'] ?? '').toString().trim();
    final updateUrl = (latestData['update_url'] ?? '').toString().trim();

    if (latestVersion.isNotEmpty && await isUpdateRequired(currentVersion)) {
      if (context.mounted) {
        showUpdateDialog(
          context,
          currentVersion: currentVersion,
          latestVersion: latestVersion,
          updateUrl: updateUrl,
        );
        return;
      }
    }

    _checkConnectivityAndSession();
  }

  //Verificador de version
  void showUpdateDialog(
    BuildContext context, {
    required String currentVersion,
    required String latestVersion,
    required String updateUrl,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Align(
            alignment: Alignment.center,
            child: Text(
              '¡Actualización requerida!',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          content: Text(
            'Está usando la versión $currentVersion y se publicó una versión '
            '$latestVersion. Por favor, actualiza la aplicación para continuar.',
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final uri = Uri.parse(updateUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } else {
                  throw Exception(
                    'No se pudo abrir el enlace de actualización.',
                  );
                }
              },
              child: const Text('Actualizar ahora'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _checkConnectivityAndSession() async {
    var connectivityResult = await _connectivity.checkConnectivity();

    // Aseguramos que connectivityResult se maneje correctamente
    if (connectivityResult.toString().contains('ConnectivityResult.none')) {
      // Manejo de no conexión a Internet
      setState(() {
        _isChecking = false; // Detenemos el indicador de progreso
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No hay conexión a internet'),
            duration: Duration(seconds: 3),
          ),
        );
      });
    } else {
      // Procede a verificar la sesión si hay conexión
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.loadAuthData();

      if (authProvider.token != null) {
        // Usuario logueado, navegar a HomeProductsGrid
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        // Usuario no logueado, navegar al LoginScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child:
            _isChecking
                ? const CircularProgressIndicator() // Mostrar progreso mientras verifica
                : GestureDetector(
                  onTap: () {
                    _checkConnectivityAndSession(); // Verificar nuevamente la conexión
                  },
                  child: const Icon(
                    Icons.wifi_off,
                    size: 80,
                    color: Colors.grey,
                  ),
                ),
      ),
    );
  }
}
