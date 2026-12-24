// import 'dart:convert';

// import 'package:material_ui/material_ui.dart';
// import 'package:http/http.dart' as http;

// class ProductSearchDialog extends StatefulWidget {
//   const ProductSearchDialog({super.key});

//   @override
//   // ignore: library_private_types_in_public_api
//   _ProductSearchDialogState createState() => _ProductSearchDialogState();
// }

// class _ProductSearchDialogState extends State<ProductSearchDialog> {

//   final TextEditingController _searchController = TextEditingController();
//   List<dynamic> _products = [];
//   bool _isLoading = false;

//   // Función para buscar productos en WooCommerce
//   Future<void> searchProducts(String query) async {
//     String consumerKey = "ck_5fcbcc65a0ffaf80e79b1c23f33bec14dd3482c3";
//     String consumerSecret = "cs_305fd71c2dcec04dcf4f8bd1d01229c10f0c3e4b";
//     String basicAuth =
//         'Basic ${base64Encode(utf8.encode('$consumerKey:$consumerSecret'))}';

//     if (query.isEmpty) {
//       setState(() {
//         _products = [];
//       });
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final String url =
//           "https://juguetes.staweno.com/wp-json/wc/v3/products?search=$query";
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {"Authorization": basicAuth},
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         setState(() {
//           _products = data;
//         });
//       } else {
//         throw Exception("Error al buscar productos: ${response.statusCode}");
//       }
//     } catch (error) {
//       // print(error);
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
// }
