import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/wishlist_provider.dart';
import 'package:pechugon/screens/home_screen.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';

Future<void> loginUser(
  BuildContext context,
  String email,
  String password,
) async {
  final response = await http.post(
    Uri.parse('https://pechugon.com/wp-json/jwt-auth/v1/token'),
    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    body: {'username': email, 'password': password},
  );

  if (response.statusCode == 200) {
    final responseData = jsonDecode(response.body);
    final token = responseData['token'];
    final userId = responseData['user_id'];
    final userName = responseData['user_display_name'];

    await Provider.of<AuthProvider>(
      context,
      listen: false,
    ).saveAuthData(token, userName, userId, email);

    await Provider.of<WishlistProvider>(
      context,
      listen: false,
    ).loadWishlistFromLocalStorage(userId.toString());

    print('Token JWT: $token');
    print('User ID: $userId');

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("¡Inicio de sesión exitoso!")));

    Provider.of<AuthProvider>(context, listen: false).loadAuthData();

    // Redirigir al usuario a la pantalla principal después del login
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  } else {
    print('Error al iniciar sesión: ${response.body}');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Error: Usuario o contraseña inválidos")),
    );
  }
}
