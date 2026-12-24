import 'dart:convert';

import 'package:http/http.dart' as http;

Future<List<dynamic>> fetchBlogPosts() async {
  final response = await http.get(
    Uri.parse(
      'https://pechugon.com/wp-json/wp/v2/posts?per_page=20&_embed=true',
    ),
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception("Error al obtener las publicaciones");
  }
}
