import 'package:flutter/material.dart';

import '../providers/report_store.dart';
import '../theme/app_theme.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/screen_content.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.store,
    required this.onReports,
    required this.onNotifications,
    required this.onLogout,
  });
  final ReportStore store;
  final VoidCallback onReports, onNotifications, onLogout;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: ScreenContent.padding,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: Color(0xFFDCEBFC),
                  foregroundColor: AppTheme.navy,
                  child: Text(
                    'EC',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Comunidad CampusFix',
                  style: text.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Sesión académica compartida',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.muted),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Consulta y registro de incidencias del campus',
                  textAlign: TextAlign.center,
                ),
                const Divider(height: 28),
                Text(
                  '${store.reports.length} reportes registrados · ${store.reports.where((r) => r.status.code == "resolved").length} resueltos',
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        QuickActionCard(
          label: 'Mis reportes',
          icon: Icons.assignment_outlined,
          onTap: onReports,
        ),
        const SizedBox(height: 8),
        QuickActionCard(
          label: 'Notificaciones',
          icon: Icons.notifications_outlined,
          onTap: onNotifications,
        ),
        const SizedBox(height: 8),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            leading: const Icon(Icons.info_outline, color: AppTheme.navy),
            title: const Text('Acerca de CampusFix'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'CampusFix permite registrar incidencias de infraestructura y servicios y consultar su seguimiento.',
              ),
              SizedBox(height: 6),
              Text('Versión académica 1.0 · Datos almacenados en Supabase'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
        ),
      ],
    );
  }
}
