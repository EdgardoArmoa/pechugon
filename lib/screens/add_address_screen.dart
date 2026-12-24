import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/auth_provider.dart';
import 'package:pechugon/screens/address_screen.dart';
import 'package:pechugon/screens/mapaScreen.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:provider/provider.dart';

import '../services/perfil_service.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  AddAddressScreenState createState() => AddAddressScreenState();
}

class AddAddressScreenState extends State<AddAddressScreen> {
  final List<String> ciudades = [
    'Asunción',
    'Areguá',
    'Capiatá',
    'Ciudad del Este',
    'Fernando de la Mora',
    'Encarnación',
    'Guarambaré',
    'Itá',
    'Itauguá',
    'Julián Augusto Saldívar',
    'Lambaré',
    'Limpio',
    'Luque',
    'Mariano Roque Alonso',
    'Nueva Italia',
    'Ñemby',
    'San Antonio',
    'San Lorenzo',
    'Villa Elisa',
    'Villeta',
    'Ypacaraí',
    'Ypané',
    'Zeballos Cué',
  ];

  final _nombreUbicacionController = TextEditingController();
  final _numeracionController = TextEditingController();
  String? ciudadSeleccionada;
  final _calleController = TextEditingController();
  double? latitud;
  double? longitud;

  @override
  Widget build(BuildContext context) {
    final token = Provider.of<AuthProvider>(context, listen: false).token;

    return Scaffold(
      backgroundColor: AppColors.yellow,
      appBar: AppBar(
        backgroundColor: AppColors.yellow,
        surfaceTintColor: Colors.transparent,
        title: const Text("Agregar direcciones"),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ), // Puedes usar otro icono si lo deseas
          onPressed: () {
            // Navegar a la pantalla deseada aquí
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AddressScreen()),
            );
            // O si quieres volver a una pantalla específica en la pila (no la inmediata anterior):
            // Navigator.pushNamedAndRemoveUntil(context, '/ruta_deseada', (route) => false);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            color: Colors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                //Nombre de la Ubicación
                TextFormField(
                  controller: _nombreUbicacionController,
                  decoration: InputDecoration(
                    labelText: 'Nombre de Ubicación',
                    prefixIcon: const Icon(
                      Icons.person_2_outlined,
                    ), // Icono a la izquierda
                    border: OutlineInputBorder(
                      // Borde para un aspecto más definido
                      borderRadius: BorderRadius.circular(
                        10.0,
                      ), // Bordes redondeados
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Campo de Numeración
                TextFormField(
                  controller: _numeracionController,
                  decoration: InputDecoration(
                    labelText: 'Número de Casa o Dpto.',
                    prefixIcon: const Icon(
                      Icons.home_outlined,
                    ), // Icono a la izquierda
                    border: OutlineInputBorder(
                      // Borde para un aspecto más definido
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),

                // Selector de Ciudad
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Ciudad',
                    border: OutlineInputBorder(
                      // Agregamos un borde
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: const BorderSide(color: Colors.blueGrey),
                    ),
                    prefixIcon: const Icon(Icons.location_city), //
                  ),
                  value: ciudadSeleccionada,
                  items:
                      ciudades.map((ciudad) {
                        return DropdownMenuItem(
                          value: ciudad,
                          child: Text(ciudad),
                        );
                      }).toList(),
                  onChanged: (value) {
                    setState(() {
                      ciudadSeleccionada = value;
                    });
                  },
                ),
                const SizedBox(height: 10),

                // Campo de Calle principal y numero
                TextFormField(
                  controller: _calleController,
                  decoration: InputDecoration(
                    labelText: 'Calle principal y numero ',
                    prefixIcon: const Icon(
                      Icons.room_outlined,
                    ), // Icono a la izquierda
                    border: OutlineInputBorder(
                      // Borde para un aspecto más definido
                      borderRadius: BorderRadius.circular(
                        10.0,
                      ), // Bordes redondeados
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Botón para Ubicar en Mapa
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gray,
                        ),
                        onPressed: () {
                          if (ciudadSeleccionada != null &&
                              _calleController.text.isNotEmpty) {
                            final direccion =
                                '$ciudadSeleccionada, ${_calleController.text}';

                            _mostrarMapa(context, direccion);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Por favor completa los campos'),
                              ),
                            );
                          }
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Text(
                            'Ubicar en Mapa',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Botón para Guardar Ubicación
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.red,
                        ),
                        onPressed: () async {
                          if (_validarCampos()) {
                            try {
                              // Supongamos que el ID del usuario se almacena en AuthProvider
                              final userId =
                                  Provider.of<AuthProvider>(
                                    context,
                                    listen: false,
                                  ).userId;

                              // Enviar datos al servidor
                              await PerfilService().crearUbicacion(token!, {
                                'nombre_ubicacion':
                                    _nombreUbicacionController.text,
                                'calle_principal': _calleController.text,
                                'numeracion': _numeracionController.text,
                                'ciudad': ciudadSeleccionada,
                                'latitud': latitud,
                                'longitud': longitud,
                                'user_id': userId,
                              });

                              // Mostrar mensaje de éxito
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Ubicación guardada exitosamente',
                                  ),
                                ),
                              );

                              // Limpiar el formulario
                              _limpiarFormulario();
                              setState(() {}); // Refrescar la lista
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          }
                        },
                        child: const Padding(
                          padding: EdgeInsets.fromLTRB(0, 10, 0, 10),
                          child: Text(
                            'Guardar dirección',
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _validarCampos() {
    if (ciudadSeleccionada == null ||
        _calleController.text.isEmpty ||
        _nombreUbicacionController.text.isEmpty ||
        _numeracionController.text.isEmpty ||
        latitud == null ||
        longitud == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos')),
      );
      return false;
    }
    return true;
  }

  void _limpiarFormulario() {
    setState(() {
      ciudadSeleccionada = null;
      _calleController.clear();
      _nombreUbicacionController.clear();
      _numeracionController.clear();
      latitud = null;
      longitud = null;
    });
  }

  void _mostrarMapa(BuildContext context, String direccion) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite que la ventana ocupe más espacio
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9, // Ocupa el 90% de la pantalla
          minChildSize: 0.5, // El mínimo que puede ocupar (50%)
          maxChildSize: 1.0, // Ocupa toda la pantalla si es necesario
          builder: (context, scrollController) {
            return MapaScreen(
              direccion: direccion,
              onUbicacionConfirmada: (ubicacionConfirmada) {
                setState(() {
                  ciudadSeleccionada = ubicacionConfirmada['ciudad'];
                  _calleController.text = ubicacionConfirmada['calle'];
                  latitud = ubicacionConfirmada['latitud'];
                  longitud = ubicacionConfirmada['longitud'];
                });
              },
            );
          },
        );
      },
    );
  }
}
