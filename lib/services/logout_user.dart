import 'package:material_ui/material_ui.dart';
import 'package:pechugon/screens/home_screen.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';

Future<void> logoutUser(BuildContext context) async {
  // Obtén la instancia del AuthProvider para manejar el estado
  final authProvider = Provider.of<AuthProvider>(context, listen: false);

  // Limpiamos los datos de autenticación del AuthProvider
  authProvider.clearAuthData();

  // Mostramos un mensaje de confirmación al usuario
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("¡Has cerrado sesión exitosamente!")),
  );

  // Opcional: Redireccionar al usuario a la pantalla inicial o de login
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => const HomeScreen()),
    (Route<dynamic> route) => false, // Elimina la pila de navegación
  );
}
