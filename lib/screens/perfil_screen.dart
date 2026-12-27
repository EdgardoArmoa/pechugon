import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/provider/auth_provider.dart';
import 'package:pechugon/screens/perfil_screen_update.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../services/perfil_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  String? _nombreUsuarioPerfil;
  String? _nombrePerfil;
  String? _apellidoPerfil;
  String? _emailPerfil;
  String? _telefonoPerfil;
  String? _direccionPerfil;
  String? _ciudadPerfil;
  String? _barrioPerfil;
  String? _imagenPerfilUrl;
  String? _razonPerfil;
  String? _rucPerfil;

  @override
  void initState() {
    super.initState();
    // Cargar datos iniciales del perfil
    _cargarDatosPerfil();
  }

  Future<void> seleccionarYSubirImagen() async {
    // Se obtienen antes de los "await", por si sales de la pantalla
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);

    void mostrar(String mensaje) => messenger.showSnackBar(SnackBar(content: Text(mensaje)));

    try {
      final imagen = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (imagen == null) return;

      final token = auth.token;
      if (token == null) {
        mostrar('Token no disponible. Inicia sesión nuevamente.');
        return;
      }

      await PerfilService().cargarImagenPerfil(token, imagen);
      mostrar('Imagen de perfil actualizada exitosamente');

      await auth.loadAuthData(); // Actualiza la foto en Mi Cuenta
      if (mounted) await _cargarDatosPerfil();
    } catch (e) {
      debugPrint('Error al actualizar la imagen: $e');
      mostrar('No se pudo actualizar la imagen.');
    }
  }

  Future<void> _cargarDatosPerfil() async {
    if (!mounted) return;
    final token = Provider.of<AuthProvider>(context, listen: false).token;

    if (token == null) return;

    try {
      final datosPerfil = await PerfilService().obtenerDatosPerfil(token);
      if (!mounted) return;
      // Rellenar los controladores con los datos obtenidos
      setState(() {
        _nombreUsuarioPerfil = datosPerfil['nombre_usuario'] ?? '';
        _nombrePerfil = datosPerfil['nombre'] ?? '';
        _apellidoPerfil = datosPerfil['apellido'] ?? '';
        _emailPerfil = datosPerfil['email'] ?? '';
        _direccionPerfil = datosPerfil['direccion'] ?? '';
        _ciudadPerfil = datosPerfil['ciudad'] ?? '';
        _barrioPerfil = datosPerfil['barrio'] ?? '';
        _telefonoPerfil = datosPerfil['telefono'] ?? '';
        _imagenPerfilUrl = datosPerfil['imagen_perfil'];
        _razonPerfil = datosPerfil['razonsocial'];
        _rucPerfil = datosPerfil['ruc'];
      });
    } catch (e) {
      debugPrint('Error al cargar el perfil: $e');
      if (!mounted) return;
      setState(() => _nombreUsuarioPerfil ??= ''); // Quita la carga infinita
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo cargar tu perfil.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    var subTitle = const TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: AppColors.yellow,
        appBar: AppBar(
          backgroundColor: AppColors.yellow,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.black),
          surfaceTintColor: Colors.transparent,
          title: const Text("Mi perfil"),
        ),
        body: Container(
          decoration: const BoxDecoration(borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)), color: Color.fromARGB(255, 255, 255, 255)),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
              child: Form(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Center(
                          child: Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.yellow, width: 2)),
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: CircleAvatar(
                                    radius: 60,
                                    backgroundImage: _imagenPerfilUrl != null ? NetworkImage(_imagenPerfilUrl!) : null,
                                    child:
                                        _imagenPerfilUrl == null
                                            ? Shimmer.fromColors(
                                              baseColor: Colors.grey[300]!,
                                              highlightColor: Colors.grey[100]!,
                                              child: CircleAvatar(radius: 60, backgroundColor: Colors.grey[300]),
                                            )
                                            : null,
                                  ),
                                ),
                              ),
                              // Botón de cámara en la esquina inferior derecha
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: IconButton(
                                  onPressed: seleccionarYSubirImagen,
                                  tooltip: 'Cambiar imagen',
                                  icon: const Icon(Icons.photo_camera, size: 22),
                                  style: IconButton.styleFrom(
                                    backgroundColor: const Color(0xFFE4E6EB),
                                    foregroundColor: Colors.black87,
                                    side: const BorderSide(color: Colors.white, width: 3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Padding(padding: EdgeInsets.fromLTRB(10, 20, 0, 0), child: Text("Datos Personales", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600))),
                    const SizedBox(height: 10),
                    _nombreUsuarioPerfil != null ? cardPerfil(subTitle, "Nombre del usuario", _nombreUsuarioPerfil, Icons.lock) : const ShimmerWidget(),
                    const SizedBox(height: 10),

                    // NOMBRE Y APELLIDO
                    _nombreUsuarioPerfil != null
                        ? Card(
                          elevation: 0,
                          child: ListTile(
                            leading: const Icon(Icons.person),
                            title: const Text("Nombre y Apellido", style: TextStyle(fontSize: 12)),
                            subtitle: Text('${_nombrePerfil.toString()} ${_apellidoPerfil.toString()}', style: subTitle),
                          ),
                        )
                        : const ShimmerWidget(),
                    const SizedBox(height: 10),

                    // EMAIL
                    _nombreUsuarioPerfil != null ? cardPerfil(subTitle, "Correo", _emailPerfil, Icons.email) : const ShimmerWidget(),

                    const SizedBox(height: 10),

                    // TELEFONO
                    _nombreUsuarioPerfil != null ? cardPerfil(subTitle, "Numero de celular", _telefonoPerfil, Icons.phone_android) : const ShimmerWidget(),

                    const SizedBox(height: 10),
                    // DIRECCION
                    _nombreUsuarioPerfil != null ? cardPerfil(subTitle, "Dirección", _direccionPerfil, Icons.place) : const ShimmerWidget(),

                    const SizedBox(height: 10),
                    // CIUDAD
                    _nombreUsuarioPerfil != null ? cardPerfil(subTitle, "Ciudada", _ciudadPerfil, Icons.location_city) : const ShimmerWidget(),
                    const SizedBox(height: 10),
                    // Barrio
                    _nombreUsuarioPerfil != null ? cardPerfil(subTitle, "Barrio", _barrioPerfil, Icons.map) : const ShimmerWidget(),
                    const SizedBox(height: 30),
                    // DATOS DE FACTURACION
                    const Padding(padding: EdgeInsets.fromLTRB(10, 20, 0, 0), child: Text("Datos de facturación", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600))),
                    // RAZON SOCIAL
                    const SizedBox(height: 10),
                    _nombreUsuarioPerfil != null ? cardPerfil(subTitle, "Nombre o Rozón Social", _razonPerfil, Icons.info) : const ShimmerWidget(),
                    const SizedBox(height: 10),

                    // RUC
                    _nombreUsuarioPerfil != null
                        ? Card(
                          elevation: 0,
                          child: ListTile(
                            leading: const Icon(Icons.info_outline),
                            title: const Text("C.I. / R.U.C.", style: TextStyle(fontSize: 12)),
                            subtitle: Text('${_rucPerfil.toString()} ', style: subTitle),
                          ),
                        )
                        : const ShimmerWidget(),
                    const SizedBox(height: 10),

                    // BOTON  ACTUALAR DATOS DE PERFIL
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 203, 53, 56)),
                            onPressed: () async {
                              await Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileUpdateScreen()));
                              if (mounted) await _cargarDatosPerfil();
                            },
                            child: const Padding(padding: EdgeInsets.all(16), child: Text('Actualizar datos', style: TextStyle(color: Colors.white))),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Card cardPerfil(TextStyle subTitle, String titulo, String? nombre, IconData icono) {
    return Card(elevation: 0, child: ListTile(leading: Icon(icono), title: Text(titulo, style: const TextStyle(fontSize: 12)), subtitle: Text(nombre ?? '', style: subTitle)));
  }
}

class ShimmerWidget extends StatelessWidget {
  const ShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        elevation: 0,
        child: ListTile(
          leading: Container(width: 24, height: 24, color: Colors.grey[300]),
          title: Container(width: 100, height: 12, color: Colors.grey[300]),
          subtitle: Container(width: 150, height: 12, color: Colors.grey[300]),
        ),
      ),
    );
  }
}
