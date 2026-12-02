import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/screen_content.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  bool _hidden = true;

  void _submit() {
    if (_form.currentState!.validate()) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Iniciar sesión')),
    body: ScreenContent(
      child: ListView(
        padding: ScreenContent.padding,
        children: [
          Text(
            'Acceso a CampusFix',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Acceso simulado. Usa un correo de ejemplo y una contraseña ficticia.',
            style: TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 22),
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Correo',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return 'Escribe tu correo';
                    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                        ? null
                        : 'Escribe un correo válido';
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  obscureText: _hidden,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _hidden = !_hidden),
                      tooltip: _hidden
                          ? 'Mostrar contraseña'
                          : 'Ocultar contraseña',
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Escribe una contraseña'
                      : null,
                ),
                const SizedBox(height: 22),
                ElevatedButton(onPressed: _submit, child: const Text('Entrar')),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
