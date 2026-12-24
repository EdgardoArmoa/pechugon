import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class WooCommerceService {
  static const String _baseUrl = "https://pechugon.com/wp-json/wc/v3";
  static const String _consumerKey = "ck_63e6d425e5f81ce3f4c34f17a791326c7f4e87c8";
  static const String _consumerSecret = "cs_1a1fa919d8578a0c4383ee1fd0568a003c092bab";

  static const Duration _timeout = Duration(seconds: 20);

  final String basicAuth = 'Basic ${base64Encode(utf8.encode('$_consumerKey:$_consumerSecret'))}';

  Map<String, String> get _headers => {"Authorization": basicAuth, "Content-Type": "application/json"};

  // Obtener productos (con paginación, búsqueda, categoría y destacados)
  Future<List<dynamic>> getProducts({int page = 1, int perPage = 20, String? search, int? category, bool? featured}) async {
    final uri = Uri.parse("$_baseUrl/products").replace(
      queryParameters: {
        "page": "$page",
        "per_page": "$perPage",
        "status": "publish",
        if (featured != null) "featured": "$featured",
        if (search != null && search.isNotEmpty) "search": search,
        if (category != null) "category": "$category",
      },
    );

    final response = await http.get(uri, headers: _headers).timeout(_timeout);

    if (response.statusCode == 200) {
      return json.decode(response.body) as List<dynamic>;
    }
    throw Exception("Error al cargar productos: ${response.statusCode}");
  }

  // Obtener solo productos destacados - Metodo
  Future<List<dynamic>> getFeaturedProducts({int page = 1, int perPage = 20, String? search, int? category}) {
    return getProducts(page: page, perPage: perPage, search: search, category: category, featured: true);
  }

  // Obtener un producto por ID
  Future<Map<String, dynamic>> getProductById(int id) async {
    final response = await http.get(Uri.parse("$_baseUrl/products/$id"), headers: _headers).timeout(_timeout);

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw Exception("Error al cargar el producto: ${response.statusCode}");
  }

  // Obtener categorías
  Future<List<dynamic>> getCategories() async {
    final uri = Uri.parse("$_baseUrl/products/categories").replace(queryParameters: {"per_page": "100", "hide_empty": "true"});

    final response = await http.get(uri, headers: _headers).timeout(_timeout);

    if (response.statusCode == 200) {
      return json.decode(response.body) as List<dynamic>;
    }
    throw Exception("Error al cargar categorías: ${response.statusCode}");
  }

  // Obtener productos relacionados
  Future<List<dynamic>> getRelatedProducts(List<int> relatedIds) async {
    try {
      if (relatedIds.isEmpty) return [];

      final String ids = relatedIds.join(",");
      final response = await http.get(Uri.parse("$_baseUrl/products?include=$ids"), headers: _headers).timeout(_timeout);

      if (response.statusCode == 200) {
        return json.decode(response.body) as List<dynamic>;
      }
      throw Exception("Error al cargar productos relacionados: ${response.statusCode}");
    } catch (e) {
      debugPrint("Error en getRelatedProducts: $e");
      return [];
    }
  }

  // Crear pedido (requiere claves con permiso de lectura/escritura)
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    final response = await http.post(Uri.parse("$_baseUrl/orders"), headers: _headers, body: json.encode(orderData)).timeout(_timeout);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw Exception("Error al crear el pedido: ${response.statusCode} ${response.body}");
  }
}
