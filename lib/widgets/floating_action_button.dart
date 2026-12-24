import 'package:material_ui/material_ui.dart';
import 'package:pechugon/screens/cart.dart';
import 'package:pechugon/utils/colors.dart';

class NewFloatingActionButton extends StatelessWidget {
  const NewFloatingActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CartScreenView()),
        );
      },
      backgroundColor: AppColors.red,
      shape: const CircleBorder(), // Color de fondo del botón
      child: const Icon(
        Icons.shopping_cart,
        color: Colors.white,
      ), // Icono de carrito
    );
  }
}
