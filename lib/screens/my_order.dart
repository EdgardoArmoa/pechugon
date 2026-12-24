import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/auth_provider.dart';
import 'package:pechugon/services/order_service.dart';
import 'package:provider/provider.dart';

String numberFormat(String x) {
  List<String> parts = x.toString().split('.');
  RegExp re = RegExp(r'\B(?=(\d{3})+(?!\d))');
  parts[0] = parts[0].replaceAll(re, '.');
  if (parts.length == 1) {
    parts.add('');
  } else {
    parts[1] = parts[1].padRight(2, '0').substring(0, 2);
  }
  return parts.join('');
}

class MyOrderScreen extends StatefulWidget {
  const MyOrderScreen({super.key});

  @override
  State<MyOrderScreen> createState() => _MyOrderScreenState();
}

class _MyOrderScreenState extends State<MyOrderScreen> {
  // Mapear los datos de la API
  Future<List<Order>> fetchOrders(int userId, String token) async {
    final url = Uri.parse(
      'https://pechugon.com/wp-json/wc/v3/orders?customer=$userId',
    );

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print('Token obtenido: $token');
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => Order.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener pedidos: ${response.statusCode}');
    }
  }

  Map<String, String> orderStatusTranslations = {
    'pending': 'Pendiente',
    'processing': 'En proceso',
    'on-hold': 'Esperando',
    'completed': 'Completo',
    'cancelled': 'Cancelado',
    'refunded': 'Reembolsado',
    'failed': 'Fallido',
  };
  String translateOrderStatus(String status) {
    return orderStatusTranslations[status] ?? 'Estado desconocido';
  }

  Map<String, Color> orderStatusColors = {
    'pending': Colors.orange, // Pendiente
    'processing': Colors.blue, // En proceso
    'on-hold': Colors.teal, // En espera
    'completed': Colors.green, // Completado
    'cancelled': Colors.red, // Cancelado
    'refunded': Colors.purple, // Reembolsado
    'failed': Colors.grey, // Fallido
  };
  Color getStatusColor(String status) {
    return orderStatusColors[status] ?? Colors.black; // Color predeterminado
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    print('User ID: ${authProvider.userId}');

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 245, 216, 41),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 245, 216, 41),
        surfaceTintColor: Colors.transparent,
        title: const Text("Mis Pedidos "),
      ),

      body: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Color.fromARGB(255, 255, 255, 255),
        ),
        child: FutureBuilder<List<Order>>(
          future: authProvider.obtenerToken().then((token) {
            if (token == null) throw Exception('Token is null');
            return fetchOrders(authProvider.userId!, token);
          }),
          builder: (context, snapshot) {
            // Manejo de estado: cargando, error o mostrando datos
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No hay pedidos disponibles.'));
            }

            final orders = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
              child: ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Stack(
                    children: [
                      Positioned(
                        top: 100,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Text(
                            textAlign: TextAlign.center,
                            translateOrderStatus(order.status),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                            ),
                          ),
                        ),
                      ),
                      Card(
                        elevation: 0,
                        child: ListTile(
                          leading: const Icon(Icons.wallet_giftcard_outlined),
                          trailing: Container(
                            alignment: Alignment.center,
                            width: 64,
                            height: 26,
                            decoration: BoxDecoration(
                              color: getStatusColor(order.status),
                              borderRadius: const BorderRadius.all(
                                Radius.circular(14),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Text(
                                textAlign: TextAlign.center,
                                translateOrderStatus(order.status),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            'Pedido #${order.id}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${order.dateCreated}\nTotal:  ₲.${numberFormat(order.total)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
