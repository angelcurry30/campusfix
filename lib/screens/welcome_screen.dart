import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/screen_content.dart';
import 'campus_shell.dart';
import 'login_screen.dart';

const campusSlogan = 'Soluciones para tu campus, en un solo lugar.';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _enter(BuildContext context, {required bool guest}) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => CampusShell(guest: guest)));
  }

  Future<void> _signIn(BuildContext context) async {
    final approved = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute<bool>(builder: (_) => const LoginScreen()));
    if (approved == true && context.mounted) _enter(context, guest: false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ScreenContent(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
        children: [
          Row(
            children: [
              const CampusMark(),
              const SizedBox(width: 12),
              Text('CampusFix', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 30),
          Container(
            height: 218,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.navy, Color(0xFF245E99)],
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: const Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.circle_outlined,
                  color: Color(0x55BDE2FF),
                  size: 188,
                ),
                Icon(
                  Icons.circle_outlined,
                  color: Color(0x55BDE2FF),
                  size: 150,
                ),
                CampusMark(size: 104),
                Positioned(
                  top: 42,
                  right: 38,
                  child: Icon(
                    Icons.build_circle,
                    color: Color(0xFFBDE2FF),
                    size: 29,
                  ),
                ),
                Positioned(
                  bottom: 36,
                  left: 38,
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Color(0xFFBDE2FF),
                    size: 25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'Bienvenido a CampusFix',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            campusSlogan,
            style: TextStyle(
              color: AppTheme.navy,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Reporta incidencias de infraestructura y servicios y consulta el avance de cada solicitud.',
            style: TextStyle(color: AppTheme.muted, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _signIn(context),
            icon: const Icon(Icons.login),
            label: const Text('Iniciar sesión'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => _enter(context, guest: true),
            child: const Text('Continuar como invitado'),
          ),
        ],
      ),
    ),
  );
}
