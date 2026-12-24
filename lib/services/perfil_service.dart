import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class PerfilService {
  // Obtener Lista de Ubicaciones Adicionales
  Future<List<dynamic>> obtenerUbicacionesAdicionales(
    String token,
    int userId,
  ) async {
    final url = Uri.parse(
      'https://pechugon.com/wp-json/ubicaciones/v1/adicionales?user_id=$userId',
    ); // Incluimos el user_id en la URL
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception('Error al obtener ubicaciones');
    }
  }

  // Obtener Lista de Ubicaciones
  Future<List<dynamic>> obtenerUbicaciones(String token) async {
    final url = Uri.parse('https://jpechugon.com/wp-json/ubicaciones/v1/lista');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      }, // Usamos el token como parámetro
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception('Error al obtener ubicaciones');
    }
  }

  // Funcion Otener datos del Perfil
  Future<Map<String, dynamic>> obtenerDatosPerfil(String token) async {
    final url = Uri.parse('https://pechugon.com/wp-json/ubicaciones/v1/perfil');
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      print('Error al obtener datos del perfil:');
      print('Status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      throw Exception('Error al obtener datos del perfil');
    }
  }

  // Crear una Nueva Ubicación adiciionales
  Future<void> crearUbicacion(
    String token,
    Map<String, dynamic> datosUbicacion,
  ) async {
    final url = Uri.parse(
      'https://pechugon.com/wp-json/ubicaciones/v1/adicionales',
    );
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(datosUbicacion),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Ubicación agregada exitosamente');
    } else {
      print('Error al agregar ubicación: ${response.statusCode}');
      print('Razón: ${response.reasonPhrase}');
      throw Exception('Error al agregar ubicación');
    }
  }

  //ELIMINAR LAS UBICACIONES ADICIONALES
  Future<void> eliminarUbicacion(String token, int id) async {
    final url = Uri.parse(
      'https://pechugon.com/wp-json/ubicaciones/v1/eliminar/$id',
    );
    final response = await http.delete(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      print('Ubicación eliminada exitosamente');
    } else {
      print('Error al eliminar ubicación: ${response.statusCode}');
      print('Razón: ${response.reasonPhrase}');
      throw Exception('Error al eliminar ubicación');
    }
  }

  // ACTUALIZAR DATOS DE PERFIL
  Future<void> actualizarDatosPerfil(
    String token,
    Map<String, dynamic> datos,
  ) async {
    final url = Uri.parse('https://pechugon.com/wp-json/ubicaciones/v1/perfil');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(datos),
    );

    if (response.statusCode == 200) {
      print('Datos actualizados exitosamente');
    } else {
      final errorBody = jsonDecode(response.body);
      throw Exception(
        'Error al actualizar datos del perfil: ${errorBody['message'] ?? 'Detalles desconocidos'}',
      );
    }
  }

  // Actualizar foto de perfil
  Future<void> cargarImagenPerfil(
    String token,
    XFile imagenSeleccionada,
  ) async {
    final url = Uri.parse(
      'https://pechugon.com/wp-json/ubicaciones/v1/perfil-imagen',
    );
    final request = http.MultipartRequest('POST', url);

    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(
      await http.MultipartFile.fromPath('imagen', imagenSeleccionada.path),
    );

    final response = await request.send();

    if (response.statusCode == 200) {
      final responseData = await response.stream.bytesToString();
      final jsonResponse = jsonDecode(responseData);

      print('Imagen subida: ${jsonResponse['url_imagen']}');
    } else {
      throw Exception('Error al subir la imagen: ${response.reasonPhrase}');
    }
  }
}
