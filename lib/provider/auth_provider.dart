import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/services/perfil_service.dart';
import 'package:pechugon/services/registrar_usuario.dart';

import '../services/wishlist_service.dart';

class AuthProvider with ChangeNotifier {
  List<dynamic>? get wishlistProducts => _wishlistProducts;
  List<dynamic>? _wishlistProducts;
  final _secureStorage = const FlutterSecureStorage();

  String? _token;
  String? _userName;
  String? _userEmail;
  int? _userId;
  String? _imagenPerfil;

  String? get token => _token;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  int? get userId => _userId;
  String? get imagenPerfil => _imagenPerfil;

  void setImagenPerfil(String url) {
    _imagenPerfil = url;
    notifyListeners();
  }

  // Cargar la sesión guardada: primero se valida el token, después el perfil
  Future<void> loadAuthData() async {
    try {
      _token = await _secureStorage.read(key: 'jwt_token');
      _userName = await _secureStorage.read(key: 'user_name');
      _userEmail = await _secureStorage.read(key: 'user_email');
      _userId = int.tryParse(await _secureStorage.read(key: 'user_id') ?? '');

      if (_token != null) {
        if (!await validateToken(_token!)) {
          await clearAuthData();
          return;
        }
        final datosPerfil = await PerfilService().obtenerDatosPerfil(_token!);
        _imagenPerfil = datosPerfil["imagen_perfil"];
        _userName = datosPerfil["nombre_usuario"] ?? _userName;
        _userEmail = datosPerfil["email"] ?? _userEmail;
        // Se guarda para mostrarlo también sin internet
        await _secureStorage.write(key: 'user_email', value: _userEmail);
      }
    } catch (e) {
      debugPrint('Error al cargar datos del perfil: $e');
    }
    notifyListeners();
  }

  // Devuelve false solo si el plugin JWT confirma que el token ya no sirve
  Future<bool> validateToken(String token) async {
    try {
      final response = await http
          .post(Uri.parse('https://pechugon.com/wp-json/jwt-auth/v1/token/validate'), headers: {'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) return true;

      final codigo = jsonDecode(response.body)['code'];
      debugPrint('Validación de sesión: ${response.statusCode} $codigo');
      return codigo != 'jwt_auth_invalid_token' && codigo != 'jwt_auth_obsolete_token';
    } catch (e) {
      debugPrint('No se pudo validar la sesión: $e');
      return true; // Sin internet o bloqueo temporal: se conserva la sesión
    }
  }

  // OBTENER TOKEN Y GUARDARLO LOCALMENTE
  Future<String?> obtenerToken() async {
    return _token ?? await const FlutterSecureStorage().read(key: 'jwt_token');
  }

  // **NUEVA**: Guardar datos de autenticación en Secure StorageC
  Future<void> saveAuthData(String token, String userName, int userId, String? imagenPerfilUrl) async {
    const secureStorage = FlutterSecureStorage();
    await secureStorage.write(key: 'jwt_token', value: token);
    await secureStorage.write(key: 'user_name', value: userName);
    await secureStorage.write(key: 'user_id', value: userId.toString());
    await secureStorage.write(key: 'imagen_perfil', value: imagenPerfilUrl);
    _token = token;
    _imagenPerfil = imagenPerfilUrl; // Actualiza también la URL en memoria
    setAuthData(token, userName, userId);
    notifyListeners(); // Asegúrate de notificar los cambios
  }

  void setToken(String newToken) {
    _token = newToken;
    notifyListeners();
  }

  // Establecer datos de autenticación en memoria
  void setAuthData(String token, String userName, int userId) {
    _token = token;
    _userName = userName;
    _userId = userId;
    notifyListeners();
  }

  // Limpiar datos de autenticación (incluido Secure Storage)
  Future<void> clearAuthData() async {
    await _secureStorage.delete(key: 'jwt_token');
    await _secureStorage.delete(key: 'user_name');
    await _secureStorage.delete(key: 'user_email');
    await _secureStorage.delete(key: 'user_id');
    await _secureStorage.delete(key: 'imagen_perfil');
    _token = null;
    _userName = null;
    _userEmail = null;
    _userId = null;
    _wishlistProducts = null;
    _imagenPerfil = null;
    notifyListeners();
  }

  // **NUEVO**: Actualizar productos de la lista de deseos
  void setWishlistProducts(List<WishlistItem> products) {
    _wishlistProducts = products;
    notifyListeners();
  }

  // Antes leía otra clave y podía dejar el token en null
  void loadToken() => loadAuthData();

  Future<String?> registerUser(String username, String email, String password) => registrarUsuario(username, email, password);
}
