import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http show get;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/wishlist_service.dart';

class WishlistProvider with ChangeNotifier {
  List<WishlistItem> _wishlist = [];
  List<WishlistItem> get wishlist => _wishlist;
  Future<void> saveWishlistToLocalStorage(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final wishlistJson = _wishlist.map((item) => item.toJson()).toList();
    prefs.setString(
      'wishlist_$userId',
      json.encode(wishlistJson),
    ); // Usar el userId recibido como parámetro
  }

  Future<void> loadWishlistFromLocalStorage(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final wishlistJson = prefs.getString(
      'wishlist_$userId',
    ); // Cargar usando el userId

    if (wishlistJson != null) {
      final List<dynamic> decodedJson = json.decode(wishlistJson);
      _wishlist =
          decodedJson.map((item) => WishlistItem.fromJson(item)).toList();
    } else {
      _wishlist = []; // Inicializar como vacía si no hay datos para el usuario
    }
    notifyListeners(); // Notificar cambios a la UI
  }

  void addToWishlist(WishlistItem item, String userId) async {
    _wishlist.add(item);
    await saveWishlistToLocalStorage(userId); // Guardar después de agregar
    notifyListeners();
  }

  void removeFromWishlist(String id, String userId) async {
    _wishlist.removeWhere((item) => item.id == id);
    await saveWishlistToLocalStorage(userId); // Guardar después de eliminar
    notifyListeners();
  }

  void addItemToWishlist(WishlistItem item, String userId) async {
    _wishlist.add(item);
    await WishlistService().saveWishlistToLocalStorage(
      userId,
      _wishlist,
    ); // Guardar la lista actualizada
    notifyListeners();
  }

  // Sincronizar con almacenamiento local o servidor
  Future<void> fetchWishlistFromServer(String token) async {
    try {
      final response = await http.get(
        Uri.parse('https://pechugon.com/wp-json/custom/v1/wishlist'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body)['items'];
        _wishlist = data.map((item) => WishlistItem.fromJson(item)).toList();
        notifyListeners();
      } else {
        print('Error al cargar la lista de deseos: ${response.body}');
        throw Exception('Error al cargar la lista de deseos.');
      }
    } catch (error) {
      print('Error en fetchWishlistFromServer: $error');
      throw Exception('Error inesperado al sincronizar la lista de deseos.');
    }
  }
}

// eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwczovL2p1Z3VldGVzLnN0YXdlbm8uY29tIiwiaWF0IjoxNzQ1NzcxMjU1LCJuYmYiOjE3NDU3NzEyNTUsImV4cCI6MTc0NjM3NjA1NSwiZGF0YSI6eyJ1c2VyIjp7ImlkIjoiMiJ9fX0.Ca51vfMFK_TuJynGaY_jArUpOi7cgJNANGVq59nUUns
