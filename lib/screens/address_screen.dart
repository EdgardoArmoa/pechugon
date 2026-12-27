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
  Future<List<dynamic>>? _ubicacionesFuture;
  String? _cachedKey;

  void _refreshUbicaciones(String token, int userId) {
    setState(() {
      _ubicacionesFuture = PerfilService().obtenerUbicacionesAdicionales(token, userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.token;
    final userId = authProvider.userId;

    if (token != null && userId != null) {
      final key = '$token|$userId';
      if (_ubicacionesFuture == null || _cachedKey != key) {
        _cachedKey = key;
        _ubicacionesFuture = PerfilService().obtenerUbicacionesAdicionales(token, userId);
      }
    }

    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: AppColors.yellow,
        appBar: AppBar(backgroundColor: AppColors.yellow, surfaceTintColor: Colors.transparent, title: const Text('Lista de direcciones')),
        body: Container(
          decoration: const BoxDecoration(borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)), color: Colors.white),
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
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
                        onPressed: () async {
                          final navigator = Navigator.of(context);
                          await navigator.push(MaterialPageRoute(builder: (_) => const AddAddressScreen()));
                          if (!mounted) return;
                          if (token != null && userId != null) {
                            _refreshUbicaciones(token, userId);
                          }
                        },
                        icon: const Icon(Icons.add_circle_outline, size: 24, color: Colors.white),
                        label: const Text('Agregar nueva dirección', style: TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Lista de Ubicaciones
                Expanded(
                  child:
                      (token == null || userId == null)
                          ? const Center(child: Text('Sesión no disponible'))
                          : FutureBuilder<List<dynamic>>(
                            future: _ubicacionesFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const Center(child: CircularProgressIndicator());
                              } else if (snapshot.hasError) {
                                return Center(child: Text('Error: ${snapshot.error}'));
                              } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                                final ubicaciones = snapshot.data!;
                                return ListView.builder(
                                  itemCount: ubicaciones.length,
                                  itemBuilder: (context, index) {
                                    final ubicacion = ubicaciones[index];
                                    final int ubicacionId = int.tryParse(ubicacion['id'].toString()) ?? 0;

                                    return Card(
                                      margin: const EdgeInsets.symmetric(vertical: 8),
                                      child: ListTile(
                                        leading: const Icon(Icons.location_on, color: Colors.green),
                                        title: Text(ubicacion['nombre_ubicacion']),
                                        subtitle: Text('${ubicacion['calle_principal']}, ${ubicacion['numeracion']} '),
                                        trailing: IconButton(
                                          icon: const Icon(Icons.delete, color: AppColors.red),
                                          onPressed: () async {
                                            final messenger = ScaffoldMessenger.of(context);
                                            final currentToken = Provider.of<AuthProvider>(context, listen: false).token;

                                            final confirmDelete = await showDialog<bool>(
                                              context: context,
                                              builder: (dialogContext) {
                                                return AlertDialog(
                                                  title: const Text('Confirmar Eliminación'),
                                                  content: const Text('¿Estás seguro de que deseas eliminar esta ubicación?'),
                                                  actions: [
                                                    TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
                                                    ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Eliminar')),
                                                  ],
                                                );
                                              },
                                            );

                                            if (confirmDelete != true) return;
                                            if (!mounted) return;

                                            try {
                                              if (currentToken == null) return;
                                              await PerfilService().eliminarUbicacion(currentToken, ubicacionId);
                                              if (!mounted) return;
                                              messenger.showSnackBar(const SnackBar(content: Text('Ubicación eliminada exitosamente')));
                                              _refreshUbicaciones(currentToken, userId);
                                            } catch (e) {
                                              if (!mounted) return;
                                              messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
                                            }
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                );
                              } else {
                                return const Center(child: Text('No hay ubicaciones disponibles'));
                              }
                            },
                          ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
