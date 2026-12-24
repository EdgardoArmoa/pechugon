import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/auth_provider.dart';
import 'package:pechugon/provider/payment_provider.dart';
import 'package:pechugon/screens/add_address_screen.dart';
import 'package:pechugon/screens/home_screen.dart';
import 'package:pechugon/services/cart_provider.dart';
import 'package:pechugon/services/perfil_service.dart';
import 'package:pechugon/services/woocommerce_service.dart';
import 'package:pechugon/widgets/select_metod_pay.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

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

class OrderConfirmationScreen extends StatefulWidget {
  final List cartItems;
  final double totalAmount;

  const OrderConfirmationScreen({
    super.key,
    required this.cartItems,
    required this.totalAmount,
  });

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  // Lista de ciudades con sus IDs
  final List<Map<String, String>> cities = [
    {'id': 'uxi7-1', 'name': 'Central, Asunción'},
    {'id': 'kwgm-2', 'name': 'Central, Areguá'},
    {'id': 'b7le-3', 'name': 'Central, Capiatá'},
    {'id': 'xzht-4', 'name': 'Central, Fernando de la Mora'},
    {'id': '4fs1-5', 'name': 'Central, Guarambaré'},
    {'id': 'leof-6', 'name': 'Central, Itá'},
    {'id': 'kp0x-7', 'name': 'Central, Itaguá'},
    {'id': 'i0ps-8', 'name': 'Central, José Augusto Saldivar'},
    {'id': '19z7-9', 'name': 'Central, Lambaré'},
    {'id': '25bl-10', 'name': 'Central, Limpio'},
    {'id': 'lzc0-11', 'name': 'Central, Luque'},
    {'id': 'd9no-12', 'name': 'Central, Mariano Roque Alonso'},
    {'id': 'a1sn-13', 'name': 'Central, Ñemby'},
    {'id': 'q3dk-14', 'name': 'Central, Nueva Italia'},
    {'id': 'hcfw-15', 'name': 'Central, San Antonio'},
    {'id': 'wo4p-16', 'name': 'Central, San Lorenzo'},
    {'id': 't6by-17', 'name': 'Central, Villa Elisa'},
    {'id': 'mxxn-18', 'name': 'Central, Villeta'},
    {'id': '8f3s-19', 'name': 'Central, Ypacaraí'},
    {'id': 'gj4e-20', 'name': 'Central, Ypané'},
  ];
  // Controlador de la selección
  String? selectedCityId; // Guardará el ID de la ciudad seleccionada

  // Controladores de texto
  final TextEditingController nameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController barrioController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController razonSocialController = TextEditingController();
  final TextEditingController rucController = TextEditingController();

  void clearFormFields() {
    nameController.clear();
    lastNameController.clear();
    addressController.clear();
    cityController.clear();
    barrioController.clear();
    emailController.clear();
    phoneController.clear();
    razonSocialController.clear();
    rucController.clear();
  }

  @override
  void dispose() {
    // Libera los recursos de los controladores
    nameController.dispose();
    lastNameController.dispose();
    addressController.dispose();
    cityController.dispose();
    barrioController.dispose();
    emailController.dispose();
    phoneController.dispose();
    razonSocialController.dispose();
    rucController.dispose();
    super.dispose();
  }

  // Enum para identificar métodos de pago
  String selectedPaymentMethod = "Efectivo";
  String callePrincipal = "Calle Falsa 123";
  String? selectedLocation; // Ubicación seleccionada
  bool tieneUbicacionesGuardadas = true; // Cambia según
  bool isLoading = true; // Estado inicial que indica cargando

  void sendOrder(
    BuildContext globalContext,
    List<Map<String, dynamic>> cartItems,
    Map<String, String> customerDetails,
  ) async {
    customerDetails['city_id'] = selectedCityId ?? '';
    try {
      final userId =
          Provider.of<AuthProvider>(globalContext, listen: false).userId;

      if (userId == null) {
        ScaffoldMessenger.of(globalContext).showSnackBar(
          const SnackBar(
            content: Text("Error: No se pudo identificar al usuario"),
          ),
        );
        return;
      }

      final paymentProvider = Provider.of<PaymentProvider>(
        globalContext,
        listen: false,
      );

      final orderData = {
        'payment_method': paymentProvider.selectedMethod,
        'customer_id': userId,
        'set_paid': false,
        'billing': customerDetails,
        'shipping': customerDetails,
        'customer_note':
            'El cliente desea pagar con: ${paymentProvider.selectedMethod}',

        'line_items':
            cartItems.map((item) {
              return {'product_id': item['id'], 'quantity': item['quantity']};
            }).toList(),
        'enlace_direccion':
            selectedLocation != null
                ? "https://maps.google.com/?q=${selectedLocation}"
                : "",
        'meta_data': [
          {
            'key': 'razon_social',
            'value': customerDetails['razon_social'] ?? '',
          },
          {'key': 'ruc', 'value': customerDetails['ruc'] ?? ''},

          // {'key': 'tipo_pago', 'value': selectedPaymentMethod},
        ],
      };

      print("Datos del pedido enviados: $orderData");

      // Enviar el pedido a WooCommerce
      final wooService = WooCommerceService();
      await wooService.createOrder(orderData);

      // Vaciar el carrito
      Provider.of<CartProvider>(globalContext, listen: false).clearCart();

      // Mostrar el SnackBar
      ScaffoldMessenger.of(globalContext).showSnackBar(
        const SnackBar(content: Text("Pedido enviado exitosamente")),
      );

      // Redirigir después de un pequeño retraso
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pushAndRemoveUntil(
          globalContext,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false, // Elimina todas las pantallas previas
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(
        globalContext,
      ).showSnackBar(SnackBar(content: Text("Error al enviar el pedido: $e")));
    }
  }

  // Instancia de AuthProvider para obtener el token del usuario
  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final perfilService = PerfilService();

    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        isLoading = false; // Indica que los datos ya se cargaron
      });
    });

    perfilService
        .obtenerDatosPerfil(authProvider.token!)
        .then((perfilData) {
          setState(() {
            nameController.text = perfilData['nombre'] ?? '';
            lastNameController.text = perfilData['apellido'] ?? '';
            addressController.text = perfilData['direccion'] ?? '';
            barrioController.text = perfilData['barrio'] ?? '';
            cityController.text = perfilData['ciudad'] ?? '';
            emailController.text = perfilData['email'] ?? '';
            phoneController.text = perfilData['telefono'] ?? '';
            razonSocialController.text = perfilData['razonsocial'] ?? '';
            rucController.text = perfilData['ruc'] ?? '';
          });
        })
        .catchError((error) {
          // print("Error al cargar datos del perfil: $error");
        });
  }

  @override
  Widget build(BuildContext context) {
    // final paymentProvider = Provider.of<PaymentProvider>(context);
    final userId = Provider.of<AuthProvider>(context, listen: false).userId;
    final token = Provider.of<AuthProvider>(context, listen: false).token;

    var outlineInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.0),
    );
    // Calcular subtotal, envío y total
    final subtotal = widget.cartItems.fold(
      0.0,
      (sum, item) => sum + double.parse(item['price']) * item['quantity'],
    );
    const shippingCost = 15000; // Costo de envío fijo
    final total = subtotal + shippingCost;
    final formKey = GlobalKey<FormState>();

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 245, 216, 41),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 245, 216, 41),
        surfaceTintColor: Colors.transparent,
        title: const Text('Detalles del pedido'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Color.fromARGB(255, 255, 255, 255),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 10),
                // Resumen del carrito
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    border: const Border(
                      top: BorderSide(color: Colors.grey, width: 1),
                      bottom: BorderSide(color: Colors.grey, width: 3),
                    ),
                  ),
                  // RESUMEN DEL CARRITO
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Subtotal:",
                            style: TextStyle(fontSize: 16),
                          ),
                          Text(
                            "₲. ${numberFormat(subtotal.toStringAsFixed(0))}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Envío:", style: TextStyle(fontSize: 16)),
                          Text(
                            "₲. ${numberFormat(shippingCost.toStringAsFixed(0))}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total:",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "₲. ${numberFormat(total.toStringAsFixed(0))}",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Facturacion y Evnvio
                const Padding(
                  padding: EdgeInsets.fromLTRB(0, 20, 0, 0),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      "Datos del usuario",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        isLoading
                            ? Shimmer.fromColors(
                              baseColor: Colors.grey[300]!,
                              highlightColor: Colors.grey[100]!,
                              child: Row(
                                children: [
                                  const Icon(Icons.person),
                                  const SizedBox(width: 5),
                                  Container(
                                    width: 100, // Ancho de placeholder
                                    height: 20, // Alto de placeholder
                                    color:
                                        Colors
                                            .grey, // Placeholder para el texto
                                  ),
                                ],
                              ),
                            )
                            : Row(
                              children: [
                                const Icon(Icons.person),
                                const SizedBox(width: 5),
                                Text(
                                  '${nameController.text} ${lastNameController.text}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                        const SizedBox(height: 10), // Espaciado entre filas
                        // Segundo Row
                        isLoading
                            ? Shimmer.fromColors(
                              baseColor: Colors.grey[300]!,
                              highlightColor: Colors.grey[100]!,
                              child: Row(
                                children: [
                                  const Icon(Icons.email),
                                  const SizedBox(width: 5),
                                  Container(
                                    width: 100,
                                    height: 20,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 20),
                                  const Icon(Icons.phone),
                                  const SizedBox(width: 5),
                                  Container(
                                    width: 100,
                                    height: 20,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            )
                            : Row(
                              children: [
                                const Icon(Icons.email),
                                const SizedBox(width: 5),
                                Text(
                                  emailController.text,
                                  style: const TextStyle(fontSize: 13),
                                ),
                                const SizedBox(width: 20),
                                const Icon(Icons.phone),
                                const SizedBox(width: 5),
                                Text(
                                  phoneController.text,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                      ],
                    ),
                  ],
                ),

                Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Campos existentes
                      const SizedBox(height: 10),

                      userId == null
                          ? Column(
                            children: [
                              // NOMBRE
                              TextFormField(
                                controller: nameController,
                                decoration: InputDecoration(
                                  labelText: 'Nombre',
                                  prefixIcon: const Icon(Icons.person),
                                  border: outlineInputBorder,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa tu nombre';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),
                              // APELLIDO
                              TextFormField(
                                controller: lastNameController,
                                decoration: InputDecoration(
                                  labelText: 'Apellido',
                                  prefixIcon: const Icon(Icons.person),
                                  border: outlineInputBorder,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa tu apellido';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),
                              const Padding(
                                padding: EdgeInsets.fromLTRB(0, 20, 0, 10),
                                child: Align(
                                  alignment: Alignment.bottomLeft,
                                  child: Text(
                                    "Datos de Contacto",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: emailController,
                                decoration: InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: const Icon(Icons.email),
                                  border: outlineInputBorder,
                                ),

                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa tu email';
                                  } else if (!RegExp(
                                    r'^[^@]+@[^@]+\.[^@]+',
                                  ).hasMatch(value)) {
                                    return 'Por favor ingresa un email válido';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: phoneController,
                                decoration: InputDecoration(
                                  labelText: 'Teléfono',
                                  prefixIcon: const Icon(Icons.phone),
                                  border: outlineInputBorder,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa tu teléfono';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          )
                          : const Padding(
                            padding: EdgeInsets.fromLTRB(0, 20, 0, 10),
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: Text(
                                "Dirección de envío ",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                      // Lista de recciones
                      FutureBuilder<List<dynamic>>(
                        future: PerfilService().obtenerUbicacionesAdicionales(
                          token!,
                          userId!,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          } else if (snapshot.hasError) {
                            return Center(
                              child: Text('Error: ${snapshot.error}'),
                            );
                          } else if (snapshot.hasData) {
                            final ubicaciones = snapshot.data!;
                            return Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value:
                                        selectedLocation, // Asigna la opción seleccionada al Dropdown
                                    decoration: InputDecoration(
                                      labelText: 'Ubicaciones guardadas',
                                      border: outlineInputBorder,
                                    ),
                                    items:
                                        ubicaciones.map((ubicacion) {
                                          final String enlaceMapa =
                                              'https://maps.google.com/?q=${ubicacion['latitud']},${ubicacion['longitud']}';

                                          final String value =
                                              '${ubicacion['calle_principal']},  Nro. de Casa o Dpto.: ${ubicacion['numeracion']} - Ubicación en GoogleMap: $enlaceMapa';
                                          return DropdownMenuItem<String>(
                                            value: value,
                                            child: Text(
                                              ubicacion['nombre_ubicacion'], // Título visible
                                            ),
                                          );
                                        }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        selectedLocation =
                                            value; // Guardar ubicación seleccionada
                                      });
                                      print('Ubicación seleccionada: $value');
                                    },
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.fromLTRB(
                                    10,
                                    0,
                                    0,
                                    0,
                                  ),
                                  width: 42,
                                  height: 42,
                                  decoration: const BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(30),
                                    ),
                                    color: Color.fromARGB(255, 203, 53, 56),
                                  ),
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.clear,
                                      color: Colors.white,
                                      size: 24,
                                    ), // Ícono de "X"
                                    onPressed: () {
                                      setState(() {
                                        selectedLocation =
                                            null; // Limpiar selección
                                      });
                                    },
                                  ),
                                ),
                              ],
                            );
                          } else {
                            return const Center(
                              child: Text('No hay ubicaciones disponibles'),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  203,
                                  53,
                                  56,
                                ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => const AddAddressScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.add_circle_outline,
                                size: 20,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Agregar dirección',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Visibility(
                        visible:
                            selectedLocation == null ||
                            !tieneUbicacionesGuardadas,
                        child: Column(
                          children: [
                            const SizedBox(height: 20),
                            // Dropdown para seleccionar la ciudad/localidad
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.location_city),
                                border: outlineInputBorder,
                                labelText: 'Seleccione una Localidad / Ciudad',
                              ),
                              value: selectedCityId,
                              items:
                                  cities.map((city) {
                                    return DropdownMenuItem<String>(
                                      value: city['name'], // ID de la ciudad
                                      child: Text(
                                        city['name']!,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    );
                                  }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedCityId =
                                      value; // Actualizar la selección
                                });
                              },
                              validator: (value) {
                                // Si hay una ubicación seleccionada, no es obligatorio
                                if (selectedLocation != null) {
                                  return null;
                                }

                                // Validación estándar si no hay ubicación seleccionada
                                if (value == null || value.isEmpty) {
                                  return 'Por favor selecciona una ciudad';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // Campo para dirección
                            TextFormField(
                              controller: addressController,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.place),
                                border: outlineInputBorder,
                                labelText:
                                    'Nombre de la calle y número de casa',
                              ),
                              validator: (value) {
                                // Si hay una ubicación seleccionada, este campo no es obligatorio
                                if (selectedLocation != null) {
                                  return null;
                                }

                                // Validación estándar
                                if (value == null || value.isEmpty) {
                                  return 'Por favor ingresa tu dirección';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // Campo para barrio
                            TextFormField(
                              controller: barrioController,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.map),
                                border: outlineInputBorder,
                                labelText: 'Barrio',
                              ),
                              validator: (value) {
                                // Si hay una ubicación seleccionada, este campo no es obligatorio
                                if (selectedLocation != null) {
                                  return null;
                                }

                                // Validación estándar
                                if (value == null || value.isEmpty) {
                                  return 'Por favor ingresa tu Barrio ';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),

                      const Padding(
                        padding: EdgeInsets.fromLTRB(0, 20, 0, 10),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Text(
                            "Datos de Facturación",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      // Nuevos campos para facturación
                      TextFormField(
                        controller: razonSocialController,
                        decoration: InputDecoration(
                          labelText: 'Razón Social',
                          prefixIcon: const Icon(Icons.person_pin_rounded),
                          border: outlineInputBorder,
                        ),
                        validator: (value) {
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: rucController,
                        decoration: InputDecoration(
                          labelText: 'RUC/Cédula',
                          prefixIcon: const Icon(Icons.info),
                          border: outlineInputBorder,
                        ),
                        validator: (value) {
                          // Este campo tampoco es obligatorio
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(0, 20, 0, 10),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      "Metodo de Pago",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                // SELECTOR DE METODO DE PAGO
                const SelectMetodPay(),

                // Text("Método seleccionado: ${paymentProvider.selectedMethod}"),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            122,
                            153,
                            12,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: () async {
                          // Verifica si el formulario es válido o si hay una ubicación guardada seleccionada
                          if (formKey.currentState!.validate() &&
                              (selectedCityId != null ||
                                  selectedLocation != null)) {
                            sendOrder(
                              context, // Contexto de la nueva pantalla
                              widget.cartItems.cast<Map<String, dynamic>>(),
                              {
                                'first_name': nameController.text,
                                'last_name': lastNameController.text,
                                'address_1':
                                    selectedLocation ?? addressController.text,
                                'address_2':
                                    'Barrio:  ${barrioController.text}',
                                'barrio': barrioController.text,
                                'city':
                                    selectedCityId ??
                                    '', // Usa un valor vacío si no aplica
                                'email': emailController.text,
                                'phone': phoneController.text,
                                'razon_social': razonSocialController.text,
                                'ruc': rucController.text,
                              },
                            );
                            print("Datos del pedido enviados: $sendOrder");

                            // Vacía el formulario después de enviar el pedido
                            clearFormFields();
                          } else {
                            // Muestra un mensaje si no se cumple la validación
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Por favor completa los campos requeridos antes de enviar el pedido',
                                ),
                              ),
                            );
                          }
                        },
                        child: const Text(
                          'Enviar Pedido',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
