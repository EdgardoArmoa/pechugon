// import 'package:woocommerce_api/woocommerce_api.dart';

// class WooCommerceService {
//   final WooCommerceAPI _api;

//   WooCommerceService()
//     : _api = WooCommerceAPI(
//         url: 'https://pechugon.com/', // Tu dominio WooCommerce
//         consumerKey:
//             'ck_63e6d425e5f81ce3f4c34f17a791326c7f4e87c8', // Clave pública
//         consumerSecret:
//             'cs_1a1fa919d8578a0c4383ee1fd0568a003c092bab', // Clave secreta
//       );

//   Future<void> createOrder(Map<String, dynamic> orderData) async {
//     try {
//       final response = await _api.postAsync('orders', orderData);
//       print('Pedido creado: $response');
//     } catch (e) {
//       print('Error al crear el pedido: $e');
//     }
//   }
// }
