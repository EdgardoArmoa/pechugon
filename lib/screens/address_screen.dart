import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/auth_provider.dart';
import 'package:pechugon/screens/add_address_screen.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:provider/provider.dart';

import '../services/perfil_service.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  AddressScreenState createState() => AddressScreenState();
}

class AddressScreenState extends State<AddressScreen> {
  @override
  Widget build(BuildContext context) {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    final userId = Provider.of<AuthProvider>(context, listen: false).userId;

    return Scaffold(
      backgroundColor: AppColors.yellow,
      appBar: AppBar(
        backgroundColor: AppColors.yellow,
        surfaceTintColor: Colors.transparent,
        title: const Text("Lista de direcciones"),
      ),
      body: Container(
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
              const SizedBox(height: 20),

              // Botón para Guardar Ubicación
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddAddressScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.add_circle_outline,
                        size: 24,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Agregar nueva dirección',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Lista de Ubicaciones
              Expanded(
                child: FutureBuilder<List<dynamic>>(
                  future: PerfilService().obtenerUbicacionesAdicionales(
                    token!,
                    userId!,
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (snapshot.hasData) {
                      final ubicaciones = snapshot.data!;
                      return ListView.builder(
                        itemCount: ubicaciones.length,
                        itemBuilder: (context, index) {
                          final ubicacion = ubicaciones[index];
                          final int ubicacionId =
                              int.tryParse(ubicacion['id'].toString()) ?? 0;

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              leading: const Icon(
                                Icons.location_on,
                                color: Colors.green,
                              ),
                              title: Text(ubicacion['nombre_ubicacion']),
                              subtitle: Text(
                                '${ubicacion['calle_principal']}, ${ubicacion['numeracion']} ',
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: AppColors.red,
                                ),
                                onPressed: () async {
                                  final confirmDelete = await showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        title: const Text(
                                          'Confirmar Eliminación',
                                        ),
                                        content: const Text(
                                          '¿Estás seguro de que deseas eliminar esta ubicación?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed:
                                                () => Navigator.pop(
                                                  context,
                                                  false,
                                                ),
                                            child: const Text('Cancelar'),
                                          ),
                                          ElevatedButton(
                                            onPressed:
                                                () => Navigator.pop(
                                                  context,
                                                  true,
                                                ),
                                            child: const Text('Eliminar'),
                                          ),
                                        ],
                                      );
                                    },
                                  );

                                  if (confirmDelete == true) {
                                    try {
                                      final token =
                                          Provider.of<AuthProvider>(
                                            context,
                                            listen: false,
                                          ).token;
                                      await PerfilService().eliminarUbicacion(
                                        token!,
                                        ubicacionId,
                                      ); // Uso de entero aquí
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Ubicación eliminada exitosamente',
                                          ),
                                        ),
                                      );
                                      setState(() {}); // Refresca la lista
                                    } catch (e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text('Error: $e')),
                                      );
                                    }
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      return const Center(
                        child: Text('No hay ubicaciones disponibles'),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
