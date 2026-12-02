import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../providers/report_store.dart';
import '../theme/app_theme.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/report_card.dart';
import '../widgets/screen_content.dart';
import '../widgets/stat_card.dart';
import '../widgets/empty_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.guest,
    required this.onNew,
    required this.onReports,
    required this.onProfile,
    required this.onNotifications,
    required this.onReport,
  });
  final ReportStore store;
  final bool guest;
  final VoidCallback onNew, onReports, onProfile, onNotifications;
  final ValueChanged<ReportModel> onReport;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final stats = [
      StatCard(
        label: 'Total',
        count: store.reports.length,
        icon: Icons.assignment_outlined,
        color: AppTheme.navy,
      ),
      for (final status in store.statuses.where((s) => store.count(s) > 0))
        StatCard(
          label: switch (status.code) {
            'received' => 'Recibidos',
            'resolved' => 'Resueltos',
            _ => status.label,
          },
          count: store.count(status),
          icon: status.icon,
          color: status.color,
        ),
    ];
    final actions = [
      QuickActionCard(
        label: 'Nuevo reporte',
        icon: Icons.add_circle_outline,
        onTap: onNew,
      ),
      QuickActionCard(
        label: 'Mis reportes',
        icon: Icons.assignment_outlined,
        onTap: onReports,
      ),
      QuickActionCard(
        label: 'Notificaciones',
        icon: Icons.notifications_outlined,
        onTap: onNotifications,
      ),
      QuickActionCard(
        label: 'Mi perfil',
        icon: Icons.person_outline,
        onTap: onProfile,
      ),
    ];
    return RefreshIndicator(
      onRefresh: store.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: ScreenContent.padding,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [AppTheme.navy, Color(0xFF245E99)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.campaign_outlined,
                  color: Color(0xFFC8E3FF),
                  size: 29,
                ),
                const SizedBox(height: 8),
                Text(
                  '¡Hola! 👋',
                  style: text.headlineMedium!.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  guest
                      ? 'Te damos la bienvenida a CampusFix. Registra incidencias y consulta su avance.'
                      : 'Te damos la bienvenida, estudiante. Consulta aquí la actividad de tus reportes.',
                  style: const TextStyle(
                    color: Color(0xFFE6F2FF),
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.navy,
                  ),
                  onPressed: onNew,
                  icon: const Icon(Icons.add),
                  label: const Text('Crear nuevo reporte'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('Resumen de reportes', style: text.titleLarge),
          const SizedBox(height: 10),
          _TileGroup(tiles: stats, desktopColumns: 5, mobileColumns: 2),
          const SizedBox(height: 22),
          Text('Accesos rápidos', style: text.titleLarge),
          const SizedBox(height: 10),
          _TileGroup(tiles: actions, desktopColumns: 2, mobileColumns: 1),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text('Reportes recientes', style: text.titleLarge),
              ),
              TextButton(onPressed: onReports, child: const Text('Ver todos')),
            ],
          ),
          for (final report in store.reports.take(3))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ReportCard(report: report, onTap: () => onReport(report)),
            ),
          if (store.reports.isEmpty)
            const EmptyState(
              title: 'Todavía no hay reportes',
              message:
                  'Usa Crear nuevo reporte para registrar la primera incidencia.',
              icon: Icons.assignment_outlined,
            ),
        ],
      ),
    );
  }
}

class _TileGroup extends StatelessWidget {
  const _TileGroup({
    required this.tiles,
    required this.desktopColumns,
    required this.mobileColumns,
  });
  final List<Widget> tiles;
  final int desktopColumns, mobileColumns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 8.0;
      final columns = constraints.maxWidth >= 560
          ? desktopColumns
          : (constraints.maxWidth >= 230 ? mobileColumns : 1);
      final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final tile in tiles) SizedBox(width: width, child: tile),
        ],
      );
    },
  );
}
