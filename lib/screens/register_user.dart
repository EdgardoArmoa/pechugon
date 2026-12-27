import 'package:material_ui/material_ui.dart';
import 'package:pechugon/screens/login.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:pechugon/widgets/app_bar.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  RegisterScreenState createState() => RegisterScreenState();
}

class RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _ocultarPassword = true;
  bool _ocultarConfirm = true;
  bool _enviando = false;

  // Requisitos de la contraseña (los mismos que valida el servidor)
  final Map<String, bool Function(String)> _requisitos = {
    'Mínimo 8 caracteres': (v) => v.length >= 8,
    'Al menos una letra': (v) => RegExp(r'\p{L}', unicode: true).hasMatch(v),
    'Al menos un número': (v) => RegExp(r'\d').hasMatch(v),
    'Al menos un símbolo (ej. ! @ # \$ . -)': (v) => RegExp(r'[^\p{L}\d\s]', unicode: true).hasMatch(v),
  };

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_enviando || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _enviando = true);

    final result = await auth.registerUser(_usernameController.text.trim(), _emailController.text.trim(), _passwordController.text);

    if (!mounted) return;
    setState(() => _enviando = false);
    messenger.showSnackBar(SnackBar(content: Text(result ?? 'Error desconocido')));

    if (result == 'Usuario registrado con éxito') {
      // Vuelve al login sin abrir una pantalla duplicada
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
    }
  }

  InputDecoration _decoracion(String label, IconData icono, {Widget? sufijo}) {
    return InputDecoration(labelText: label, prefixIcon: Icon(icono), suffixIcon: sufijo, errorMaxLines: 2, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.0)));
  }

  Widget _ojo(bool oculto, VoidCallback alTocar) {
    return IconButton(
      tooltip: oculto ? 'Mostrar contraseña' : 'Ocultar contraseña',
      icon: Icon(oculto ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      onPressed: alTocar,
    );
  }

  // Lista que se va marcando mientras el usuario escribe
  Widget _listaRequisitos() {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _passwordController,
      builder: (context, valor, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final requisito in _requisitos.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(requisito.value(valor.text) ? Icons.check_circle : Icons.circle_outlined, size: 16, color: requisito.value(valor.text) ? Colors.green : Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(child: Text(requisito.key, style: const TextStyle(fontSize: 12))),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.yellow,
      appBar: const NewAppBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)), color: Colors.white),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: AutofillGroup(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.yellow),
                          child: const Icon(Icons.app_registration, size: 50, color: Colors.white),
                        ),
                        const SizedBox(height: 40),
                        TextFormField(
                          controller: _usernameController,
                          decoration: _decoracion('Nombre de Usuario', Icons.person),
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.newUsername],
                          validator: (value) {
                            if (!RegExp(r'^[a-zA-Z0-9._-]{3,30}$').hasMatch(value?.trim() ?? '')) {
                              return 'Usa de 3 a 30 letras sin tildes, números, punto o guion';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _emailController,
                          decoration: _decoracion('Correo Electrónico', Icons.email),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.email],
                          validator: (value) {
                            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value?.trim() ?? '')) {
                              return 'Por favor, introduce un correo válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _passwordController,
                          decoration: _decoracion('Contraseña', Icons.lock, sufijo: _ojo(_ocultarPassword, () => setState(() => _ocultarPassword = !_ocultarPassword))),
                          obscureText: _ocultarPassword,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.newPassword],
                          validator: (value) {
                            final cumple = _requisitos.values.every((regla) => regla(value ?? ''));
                            return cumple ? null : 'La contraseña no cumple los requisitos';
                          },
                        ),
                        const SizedBox(height: 8),
                        _listaRequisitos(),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _confirmController,
                          decoration: _decoracion(
                            'Repetir Contraseña',
                            Icons.lock_outline,
                            sufijo: _ojo(_ocultarConfirm, () => setState(() => _ocultarConfirm = !_ocultarConfirm)),
                          ),
                          obscureText: _ocultarConfirm,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _register(),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Repite tu contraseña';
                            if (value != _passwordController.text) return 'Las contraseñas no coinciden';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red, elevation: 0),
                            onPressed: _enviando ? null : _register,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child:
                                  _enviando
                                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                                      : const Text('Registrarse', style: TextStyle(color: Colors.white, fontSize: 18)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
