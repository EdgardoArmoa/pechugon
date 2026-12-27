import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Devuelve 'Usuario registrado con éxito' o el mensaje de error.
Future<String> registrarUsuario(String username, String email, String password) async {
  try {
    final response = await http
        .post(
          Uri.parse('https://pechugon.com/wp-json/pechugon/v1/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': username.trim(), 'email': email.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 201) return 'Usuario registrado con éxito';

    final data = jsonDecode(response.body);
    return data['message']?.toString() ?? 'Error al registrar (${response.statusCode})';
  } catch (e) {
    debugPrint('Error en registrarUsuario: $e');
    return 'No se pudo conectar. Intentá de nuevo.';
  }
}
