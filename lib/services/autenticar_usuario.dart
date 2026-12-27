import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/wishlist_provider.dart';
import 'package:pechugon/screens/home_screen.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';

Future<void> loginUser(BuildContext context, String email, String password) async {
  // Se obtienen antes de los "await" para no usar el context después
  final auth = context.read<AuthProvider>();
  final wishlist = context.read<WishlistProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  void mostrar(String mensaje) => messenger.showSnackBar(SnackBar(content: Text(mensaje)));

  try {
    final response = await http
        .post(
          Uri.parse('https://pechugon.com/wp-json/jwt-auth/v1/token'),
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          body: {'username': email.trim(), 'password': password},
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      debugPrint('Error al iniciar sesión (${response.statusCode}): ${response.body}');
      mostrar('Error: Usuario o contraseña inválidos');
      return;
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;

    // Según el plugin JWT, los datos vienen dentro de "data" o en la raíz
    final data = body['data'] is Map ? body['data'] as Map : body;
    final token = data['token']?.toString();
    final userName = (data['displayName'] ?? data['user_display_name'])?.toString();
    final userId = int.tryParse('${data['id'] ?? data['user_id']}');

    if (token == null || userName == null || userId == null) {
      // Solo se muestran los nombres de los campos, nunca el token
      debugPrint('Respuesta inesperada. Campos: ${body.keys} / ${data.keys}');
      mostrar('No se pudo iniciar sesión. Respuesta inesperada del servidor.');
      return;
    }

    // El último parámetro es la URL de la imagen de perfil, no el correo
    await auth.saveAuthData(token, userName, userId, null);
    await wishlist.loadWishlistFromLocalStorage(userId.toString());

    mostrar('¡Inicio de sesión exitoso!');
    unawaited(auth.loadAuthData());

    navigator.pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
  } on TimeoutException {
    mostrar('El servidor tardó demasiado. Intentá de nuevo.');
  } on http.ClientException catch (e) {
    debugPrint('Error de conexión: $e');
    mostrar('No se pudo conectar. Revisá tu internet.');
  } catch (e, stack) {
    debugPrint('Error en loginUser: $e\n$stack');
    mostrar('Ocurrió un error al iniciar sesión.');
  }
}
