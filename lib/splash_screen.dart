import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/auth_provider.dart';
import 'package:pechugon/screens/home_screen.dart';
import 'package:pechugon/screens/login.dart';
import 'package:pechugon/services/version.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

enum SplashStatus { checking, noConnection, updateRequired, goHome, goLogin }

class SplashStateModel {
  final SplashStatus status;
  final String? currentVersion;
  final String? latestVersion;
  final String? updateUrl;

  const SplashStateModel({required this.status, this.currentVersion, this.latestVersion, this.updateUrl});
}

class SplashController extends ChangeNotifier {
  final Connectivity _connectivity;
  final AuthProvider _authProvider;

  SplashStateModel _state = const SplashStateModel(status: SplashStatus.checking);
  SplashStateModel get state => _state;

  bool _disposed = false;
  bool _isRunning = false;

  SplashController(this._connectivity, this._authProvider);

  Future<void> runStartupChecks() async {
    if (_isRunning || _disposed) return;
    _isRunning = true;

    _setState(const SplashStateModel(status: SplashStatus.checking));

    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      if (_disposed) return;

      final hasNoConnection = connectivityResult.toString().contains('ConnectivityResult.none');
      if (hasNoConnection) {
        _setState(const SplashStateModel(status: SplashStatus.noConnection));
        return;
      }

      final currentVersion = await getAppVersion();
      final latestData = await getLatestVersion();
      if (_disposed) return;

      final latestVersion = (latestData['latest_version'] ?? '').toString().trim();
      final updateUrl = (latestData['update_url'] ?? '').toString().trim();

      if (latestVersion.isNotEmpty && await isUpdateRequired(currentVersion)) {
        if (_disposed) return;
        _setState(SplashStateModel(status: SplashStatus.updateRequired, currentVersion: currentVersion, latestVersion: latestVersion, updateUrl: updateUrl));
        return;
      }

      await _authProvider.loadAuthData();
      if (_disposed) return;

      _setState(SplashStateModel(status: _authProvider.token != null ? SplashStatus.goHome : SplashStatus.goLogin));
    } finally {
      _isRunning = false;
    }
  }

  void _setState(SplashStateModel next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  late final SplashController _controller;
  bool _initialized = false;
  bool _dialogShown = false;
  bool _navigated = false;
  SplashStatus? _lastSnackbarStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _initialized) return;
      final authProvider = context.read<AuthProvider>();
      _controller = SplashController(Connectivity(), authProvider);
      _controller.addListener(_onControllerStateChanged);
      _initialized = true;
      _controller.runStartupChecks();
    });
  }

  void _onControllerStateChanged() {
    if (!mounted) return;
    final currentState = _controller.state;

    switch (currentState.status) {
      case SplashStatus.checking:
        setState(() {});
        break;

      case SplashStatus.noConnection:
        setState(() {});
        if (_lastSnackbarStatus != SplashStatus.noConnection) {
          _lastSnackbarStatus = SplashStatus.noConnection;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No hay conexión a internet'), duration: Duration(seconds: 3)));
        }
        break;

      case SplashStatus.updateRequired:
        if (_dialogShown) return;
        _dialogShown = true;
        _showUpdateDialog(currentVersion: currentState.currentVersion ?? '', latestVersion: currentState.latestVersion ?? '', updateUrl: currentState.updateUrl ?? '');
        break;

      case SplashStatus.goHome:
        _navigateOnce(const HomeScreen());
        break;

      case SplashStatus.goLogin:
        _navigateOnce(const LoginScreen());
        break;
    }
  }

  void _navigateOnce(Widget destination) {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => destination));
  }

  Future<void> _showUpdateDialog({required String currentVersion, required String latestVersion, required String updateUrl}) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Align(alignment: Alignment.center, child: Text('¡Actualización requerida!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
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
                  throw Exception('No se pudo abrir el enlace de actualización.');
                }
              },
              child: const Text('Actualizar ahora'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    if (_initialized) {
      _controller.removeListener(_onControllerStateChanged);
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isChecking = !_initialized || _controller.state.status == SplashStatus.checking;

    return Scaffold(
      backgroundColor: AppColors.yellow,
      body: Center(
        child:
            isChecking
                ? SizedBox(
                  width: 188,
                  height: 188,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const SizedBox.expand(child: CircularProgressIndicator(color: AppColors.red, strokeWidth: 3)),
                      ClipOval(child: Image.asset('assets/splah_screen_light.png', width: 180, height: 180, fit: BoxFit.cover)),
                    ],
                  ),
                )
                : GestureDetector(
                  onTap: () {
                    _lastSnackbarStatus = null;
                    _controller.runStartupChecks();
                  },
                  child: const Icon(Icons.wifi_off, size: 80, color: Colors.grey),
                ),
      ),
    );
  }
}
