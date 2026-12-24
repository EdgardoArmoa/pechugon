import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/services/perfil_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/wishlist_service.dart';

class AuthProvider with ChangeNotifier {
  List<dynamic>? get wishlistProducts => _wishlistProducts;
  List<dynamic>? _wishlistProducts;
  final _secureStorage = const FlutterSecureStorage();

  String? _token;
  String? _userName;
  int? _userId;
  String? _imagenPerfil;

  String? get token => _token;
  String? get userName => _userName;
  int? get userId => _userId;
  String? get imagenPerfil => _imagenPerfil;

  void setImagenPerfil(String url) {
    _imagenPerfil = url;
    notifyListeners();
  }

  // **NUEVA**: Cargar datos de autenticación desde Secure Storage
  Future<void> loadAuthData() async {
    try {
      _token = await _secureStorage.read(key: 'jwt_token');
      _userName = await _secureStorage.read(key: 'user_name');
      _userId = int.tryParse(await _secureStorage.read(key: 'user_id') ?? '');

      if (_token != null) {
        // OBTENER TODOS LOS DATOS DE PERFIL
        final perfilService = PerfilService();
        final datosPerfil = await perfilService.obtenerDatosPerfil(_token!);
        _imagenPerfil = datosPerfil["imagen_perfil"];
        _userName = datosPerfil["nombre_usuario"];
        notifyListeners();

        print("Datos del perfil: $datosPerfil");
        print("Username: $_userName");

        final isValid = await validateToken(_token!);
        if (!isValid) {
          await clearAuthData();
        } else {
          print('Sesión activa con el token: $_token');
        }
      } else {
        print('No hay token almacenado. Requiere iniciar sesión.');
      }
    } catch (e) {
      print('Error al cargar datos del perfil: $e');
    }
    notifyListeners();
  }

  Future<bool> validateToken(String token) async {
    try {
      final response = await http.post(
        Uri.parse('https://pechugon.com/wp-json/jwt-auth/v1/token/validate'),
        headers: {'Authorization': 'Bearer $token'},
      );
      return response.statusCode == 200;
    } catch (e) {
      // print('Error validando token: $e');
      return false;
    }
  }

  // OBTENER TOKEN Y GUARDARLO LOCALMENTE
  Future<String?> obtenerToken() async {
    return _token ?? await const FlutterSecureStorage().read(key: 'jwt_token');
  }

  // **NUEVA**: Guardar datos de autenticación en Secure StorageC
  Future<void> saveAuthData(
    String token,
    String userName,
    int userId,
    String? imagenPerfilUrl,
  ) async {
    const secureStorage = FlutterSecureStorage();
    await secureStorage.write(key: 'jwt_token', value: token);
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
    await _secureStorage.delete(key: 'user_id');
    await _secureStorage.delete(key: 'imagen_perfil');
    _token = null;
    _userName = null;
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

  void loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    notifyListeners();
  }

  // Función para registrar usuarios
  Future<String?> registerUser(
    String username,
    String email,
    String password,
  ) async {
    try {
      final headers = {'Content-Type': 'application/json'};
      if (_token != null && _token!.isNotEmpty) {
        headers['Authorization'] = 'Bearer $_token';
      }
      final response = await http.post(
        Uri.parse('https://pechugon.com/wp-json/custom-api/v1/register'),
        headers: headers,
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return "Usuario registrado con éxito";
      } else if (response.statusCode == 400) {
        final responseBody = jsonDecode(response.body);
        return responseBody['message'] ?? "Error: El usuario ya existe.";
      } else {
        final responseBody = jsonDecode(response.body);
        return responseBody['message'] ??
            "Error inesperado: verifica los datos enviados.";
      }
    } catch (e) {
      return "Error de conexión: $e";
    }
  }
}
