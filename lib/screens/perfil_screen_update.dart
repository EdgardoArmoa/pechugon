import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/auth_provider.dart';
import 'package:provider/provider.dart';

import '../services/perfil_service.dart';

class ProfileUpdateScreen extends StatefulWidget {
  const ProfileUpdateScreen({super.key});

  @override
  ProfileUpdateScreenState createState() => ProfileUpdateScreenState();
}

class ProfileUpdateScreenState extends State<ProfileUpdateScreen> {
  // final _formKey = GlobalKey<FormState>();

  // Controladores para los campos
  late TextEditingController _nombreUsuarioController;
  late TextEditingController _nombreController;
  late TextEditingController _apellidoController;
  late TextEditingController _emailController;
  late TextEditingController _direccionController;
  late TextEditingController _ciudadController;
  late TextEditingController _barrioController;
  late TextEditingController _telefonoController;
  late TextEditingController _razonsocialController;
  late TextEditingController _rucController;
  @override
  void initState() {
    super.initState();
    _nombreUsuarioController = TextEditingController();
    _nombreController = TextEditingController();
    _apellidoController = TextEditingController();
    _emailController = TextEditingController();
    _direccionController = TextEditingController();
    _ciudadController = TextEditingController();
    _barrioController = TextEditingController();
    _telefonoController = TextEditingController();
    _razonsocialController = TextEditingController();
    _rucController = TextEditingController();
    // Cargar datos iniciales del perfil
    _cargarDatosPerfil();
  }

  @override
  void dispose() {
    // Liberar controladores al cerrar la pantalla
    _nombreUsuarioController.dispose();
    _nombreController.dispose();
    _apellidoController.dispose();
    _emailController.dispose();
    _direccionController.dispose();
    _ciudadController.dispose();
    _barrioController.dispose();
    _telefonoController.dispose();
    _razonsocialController.dispose();
    _rucController.dispose();
    super.dispose();
  }

  Future<void> _cargarDatosPerfil() async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;

    if (token != null) {
      final datosPerfil = await PerfilService().obtenerDatosPerfil(token);

      // Rellenar los controladores con los datos obtenidos
      setState(() {
        _nombreUsuarioController.text = datosPerfil['nombre_usuario'] ?? '';
        _nombreController.text = datosPerfil['nombre'] ?? '';
        _apellidoController.text = datosPerfil['apellido'] ?? '';
        _emailController.text = datosPerfil['email'] ?? '';
        _direccionController.text = datosPerfil['direccion'] ?? '';
        _ciudadController.text = datosPerfil['ciudad'] ?? '';
        _barrioController.text = datosPerfil['barrio'] ?? '';
        _telefonoController.text = datosPerfil['telefono'] ?? '';
        _razonsocialController.text = datosPerfil['razonsocial'] ?? '';
        _rucController.text = datosPerfil['ruc'] ?? '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // final authProvider = Provider.of<AuthProvider>(context);

    var outlineInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.0),
    );
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 253, 226, 229),
      appBar: AppBar(title: const Text("Actualizar perfil")),
      body: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Color.fromARGB(255, 255, 255, 255),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  const SizedBox(height: 30),
                  TextFormField(
                    controller: _nombreUsuarioController,
                    decoration: InputDecoration(
                      labelText: 'Nombre de Usuario',
                      prefixIcon: const Icon(Icons.person),
                      border: outlineInputBorder,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, introduce un nombre de usuario';
                      }
                      return null;
                    },
                    // onSaved: () {},
                  ),

                  const SizedBox(height: 30),
                  TextFormField(
                    controller: _nombreController,
                    decoration: InputDecoration(
                      labelText: 'Nombre ',
                      prefixIcon: const Icon(Icons.person),
                      border: outlineInputBorder,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, introduce un nombre de usuario';
                      }
                      return null;
                    },
                    // onSaved: () {},
                  ),
                  const SizedBox(height: 30),
                  TextFormField(
                    controller: _apellidoController,
                    decoration: InputDecoration(
                      labelText: 'Apellido',
                      prefixIcon: const Icon(Icons.person),
                      border: outlineInputBorder,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, introduce un nombre de usuario';
                      }
                      return null;
                    },
                    // onSaved: () {},
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: 'Correo Electrónico',
                      prefixIcon: const Icon(Icons.email),
                      border: outlineInputBorder,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, introduce un correo electrónico';
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return 'Por favor, introduce un correo válido';
                      }
                      return null;
                    },
                    // onSaved: (value) {_email = value!;                 },
                  ),
                  const SizedBox(height: 30),
                  TextFormField(
                    controller: _telefonoController,
                    decoration: InputDecoration(
                      labelText: 'Telefono',
                      prefixIcon: const Icon(Icons.person),
                      border: outlineInputBorder,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, introduce un nombre de usuario';
                      }
                      return null;
                    },
                    // onSaved: () {},
                  ),
                  const SizedBox(height: 30),
                  TextFormField(
                    controller: _direccionController,
                    decoration: InputDecoration(
                      labelText: 'Dirección',
                      prefixIcon: const Icon(Icons.person),
                      border: outlineInputBorder,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, introduce un nombre de usuario';
                      }
                      return null;
                    },
                    // onSaved: () {},
                  ),

                  const SizedBox(height: 30),
                  TextFormField(
                    controller: _ciudadController,
                    decoration: InputDecoration(
                      labelText: 'Ciudad',
                      prefixIcon: const Icon(Icons.person),
                      border: outlineInputBorder,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, introduce un nombre de usuario';
                      }
                      return null;
                    },
                    // onSaved: () {},
                  ),
                  const SizedBox(height: 30),
                  // BARRIO
                  TextFormField(
                    controller: _barrioController,
                    decoration: InputDecoration(
                      labelText: 'Barrio',
                      prefixIcon: const Icon(Icons.map),
                      border: outlineInputBorder,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, introduce un nombre de usuario';
                      }
                      return null;
                    },
                    // onSaved: () {},
                  ),
                  // RAZON SOCIAL
                  const SizedBox(height: 30),
                  TextFormField(
                    controller: _razonsocialController,
                    decoration: InputDecoration(
                      labelText: 'Razon Social',
                      prefixIcon: const Icon(Icons.person),
                      border: outlineInputBorder,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, introduce un nombre de usuario';
                      }
                      return null;
                    },
                    // onSaved: () {},
                  ),
                  // RUC
                  const SizedBox(height: 30),
                  TextFormField(
                    controller: _rucController,
                    decoration: InputDecoration(
                      labelText: 'C.I. / R.U.C.',
                      prefixIcon: const Icon(Icons.person),
                      border: outlineInputBorder,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, introduce un nombre de usuario';
                      }
                      return null;
                    },
                    // onSaved: () {},
                  ),

                  const SizedBox(height: 30),

                  // BOTON  ACTUALAR DATOS DE PERFIL
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              255,
                              180,
                              211,
                              66,
                            ),
                          ),
                          onPressed: () async {
                            final token =
                                Provider.of<AuthProvider>(
                                  context,
                                  listen: false,
                                ).token;

                            if (token != null) {
                              try {
                                await PerfilService().actualizarDatosPerfil(
                                  token,
                                  {
                                    'nombre': _nombreController.text,
                                    'apellido': _apellidoController.text,
                                    'email': _emailController.text,
                                    'direccion': _direccionController.text,
                                    'ciudad': _ciudadController.text,
                                    'barrio': _barrioController.text,
                                    'telefono': _telefonoController.text,
                                    'razonsocial': _razonsocialController.text,
                                    'ruc': _rucController.text,
                                  },
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Datos guardados exitosamente',
                                    ),
                                  ),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')),
                                );
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Inicia sesión para continuar'),
                                ),
                              );
                            }
                          },
                          child: const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Actualizar datos',
                              style: TextStyle(color: Colors.white),
                            ),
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
      ),
    );
  }
}
