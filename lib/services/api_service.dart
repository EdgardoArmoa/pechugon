import 'dart:convert';

import 'package:http/http.dart' as http show get;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';

class ApiService {
  Future<int> fetchWishlistId(BuildContext context) async {
    try {
      // Obtenemos el token desde AuthProvider
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      // Verificamos si el token está disponible
      if (token == null) {
        throw Exception('Token no disponible. Por favor, inicia sesión.');
      }

      // Hacemos la solicitud a la API
      final response = await http.get(
        Uri.parse('https://pechugon.com/wp-json/custom/v1/wishlist'),
        headers: {'Authorization': 'Bearer $token'},
      );

      // Validamos la respuesta del servidor
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['wishlist_id'] != null) {
          return responseData['wishlist_id']; // Devuelve el wishlist_id
        } else {
          throw Exception('El servidor no devolvió un wishlist_id válido.');
        }
      } else if (response.statusCode == 401) {
        // Manejo de errores de autenticación
        throw Exception(
          'Autenticación fallida. Por favor, verifica tus credenciales.',
        );
      } else {
        // Otros posibles errores
        throw Exception(
          'Error al obtener el ID de la lista de deseos: ${response.body}',
        );
      }
    }
    // Lo volvemos a lanzar para manejarlo más arriba si es necesario
    catch (error) {
      print('Error en fetchWishlistId: $error');
      return Future.error(
        'No se pudo cargar la lista de deseos. Por favor, verifica tu conexión o inicia sesión.',
      );
    }
  }
}
