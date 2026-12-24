import 'package:material_ui/material_ui.dart';
import 'package:pechugon/screens/home_screen.dart';
import 'package:pechugon/screens/register_user.dart';
import 'package:pechugon/services/autenticar_usuario.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _obscureText = true; // Para controlar la visibilidad de la contraseña

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 245, 216, 41),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 245, 216, 41),
        surfaceTintColor: Colors.transparent,
        title: const Text("Iniciar Sesión"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            color: Color.fromARGB(255, 255, 255, 255),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(50)),
                    color: Color.fromARGB(255, 203, 53, 56),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(20),
                    child: Icon(Icons.key, size: 60, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 40.0),
                TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: "Usuario",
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
                  keyboardType:
                      TextInputType
                          .emailAddress, // Sugiere el teclado de correo
                ),
                const SizedBox(height: 20.0),

                TextFormField(
                  controller: passwordController,
                  decoration: InputDecoration(
                    labelText: "Contraseña",
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                    ), // Icono a la izquierda
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    suffixIcon: IconButton(
                      // Widget a la derecha (para el icono del ojo)
                      icon: Icon(
                        _obscureText
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureText =
                              !_obscureText; // Cambia el estado de la visibilidad
                        });
                      },
                    ),
                  ),
                  obscureText: _obscureText, // Controla si el texto está oculto
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            203,
                            53,
                            56,
                          ),
                        ),
                        onPressed: () async {
                          // Pasar los valores del correo y la contraseña a loginUser
                          await loginUser(
                            context,
                            emailController.text, // Valor del campo de correo
                            passwordController
                                .text, // Valor del campo de contraseña
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Text(
                            "Iniciar Sesión",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text("¿Y si no soy usuario?... ↓"),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color.fromARGB(
                            255,
                            61,
                            61,
                            61,
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterScreen(),
                            ),
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Text(
                            "Registrate",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(
                              color: Color.fromARGB(255, 203, 53, 56),
                              width: 2,
                            ), // Define el color y el ancho del borde
                            borderRadius: BorderRadius.circular(
                              20,
                            ), // Opcional: para bordes redondeados
                          ),
                        ),

                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HomeScreen(),
                            ),
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Text(
                            "Seguir sin logear",
                            style: TextStyle(
                              color: Color.fromARGB(255, 203, 53, 56),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
