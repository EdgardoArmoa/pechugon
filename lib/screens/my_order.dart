import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/model/order_service.dart';
import 'package:pechugon/provider/auth_provider.dart';
import 'package:pechugon/utils/colors.dart';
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
  Future<List<Order>> fetchOrders(String token) async {
    final url = Uri.parse('https://pechugon.com/wp-json/pechugon/v1/mis-pedidos');

    final response = await http.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}).timeout(const Duration(seconds: 20));
    // print('Token obtenido: $token');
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

  late Future<List<Order>> _pedidos;

  @override
  void initState() {
    super.initState();
    _pedidos = _cargarPedidos();
  }

  Future<List<Order>> _cargarPedidos() async {
    final token = await context.read<AuthProvider>().obtenerToken();
    if (token == null) throw Exception('Token is null');
    return fetchOrders(token);
  }

  Future<void> _recargar() async {
    final nuevos = _cargarPedidos();
    setState(() {
      _pedidos = nuevos;
    });
    try {
      await nuevos; // El indicador gira hasta que termina la carga
    } catch (_) {
      // El FutureBuilder ya muestra el error
    }
  }

  // Mensaje centrado que también se puede deslizar
  Widget _mensaje(String texto) {
    return CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [SliverFillRemaining(child: Center(child: Text(texto)))]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.yellow,
      appBar: AppBar(
        backgroundColor: AppColors.yellow,
        iconTheme: const IconThemeData(color: Colors.black),
        surfaceTintColor: Colors.transparent,
        title: const Text("Mis Pedidos "),
      ),

      body: Container(
        decoration: const BoxDecoration(borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)), color: Color.fromARGB(255, 255, 255, 255)),
        child: RefreshIndicator(
          color: AppColors.red,
          onRefresh: _recargar,
          child: FutureBuilder<List<Order>>(
            future: _pedidos,
            builder: (context, snapshot) {
              // Manejo de estado: cargando, error o mostrando datos
              if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator(color: AppColors.yellow));
              } else if (snapshot.hasError) {
                debugPrint('Error al cargar pedidos: ${snapshot.error}');
                return _mensaje('No se pudieron cargar tus pedidos.');
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return _mensaje('No hay pedidos disponibles.');
              }

              final orders = snapshot.data!;
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Stack(
                      children: [
                        Positioned(
                          top: 100,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Text(textAlign: TextAlign.center, translateOrderStatus(order.status), style: const TextStyle(color: Colors.white, fontSize: 8)),
                          ),
                        ),
                        Card(
                          elevation: 0,
                          child: ListTile(
                            leading: const Icon(Icons.receipt_long_outlined),
                            trailing: Container(
                              alignment: Alignment.center,
                              width: 64,
                              height: 26,
                              decoration: BoxDecoration(color: getStatusColor(order.status), borderRadius: const BorderRadius.all(Radius.circular(14))),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Text(textAlign: TextAlign.center, translateOrderStatus(order.status), style: const TextStyle(color: Colors.white, fontSize: 8)),
                              ),
                            ),
                            title: Text('Pedido #${order.id}', style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${order.dateCreated}\nTotal:  ₲.${numberFormat(order.total)}', style: const TextStyle(fontSize: 12)),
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
      ),
    );
  }
}
