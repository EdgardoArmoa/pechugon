// import 'package:material_ui/material_ui.dart';
// import 'package:pechugon/provider/auth_provider.dart';
// import 'package:pechugon/provider/notificaciones_provider.dart';
// import 'package:provider/provider.dart';

// class TestScreen extends StatefulWidget {
//   @override
//   _TestScreenState createState() => _TestScreenState();
// }

// class _TestScreenState extends State<TestScreen> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       final authProvider = Provider.of<AuthProvider>(context, listen: false);
//       final provider = Provider.of<NotificacionesProvider>(
//         context,
//         listen: false,
//       );
//       provider.obtenerNotificaciones(authProvider.userId!);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(); // Replace with your widget tree
//   }
// }
