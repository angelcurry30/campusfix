import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../providers/report_store.dart';
import '../theme/app_theme.dart';
import '../widgets/screen_content.dart';
import '../widgets/status_badge.dart';
import '../widgets/remote_evidence.dart';
import '../services/data_error_message.dart';
import 'new_report_screen.dart';

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({
    super.key,
    required this.report,
    required this.store,
  });
  final ReportModel report;
  final ReportStore store;
  Future<void> _edit(BuildContext context, ReportModel current) async {
    await Navigator.of(context).push<ReportModel>(
      MaterialPageRoute(
        builder: (_) => NewReportScreen(store: store, report: current),
      ),
    );
  }

  Future<void> _delete(BuildContext context, ReportModel current) async {
    if (store.busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar reporte?'),
        content: Text(
          'Se eliminará ${current.id}: ${current.title}. También se borrarán su seguimiento y sus avisos. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar definitivamente'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await store.delete(current);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reporte ${current.id} eliminado')),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              dataErrorMessage(
                error,
                'No se pudo eliminar el reporte. Inténtalo de nuevo.',
              ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _change(BuildContext context, ReportStatus status) async {
    try {
      await store.changeStatus(report.id, status);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Estado actualizado')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              dataErrorMessage(
                error,
                'No se pudo actualizar el estado. Inténtalo de nuevo.',
              ),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del reporte')),
      body: ScreenContent(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final matches = store.reports.where((r) => r.id == report.id);
            if (matches.isEmpty) {
              if (store.busy) {
                return const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Eliminando reporte',
                  ),
                );
              }
              return const Center(
                child: Text('Este reporte ya no está disponible.'),
              );
            }
            final current = matches.first;
            return ListView(
              padding: ScreenContent.padding,
              children: [
                if (store.loading || store.busy)
                  const LinearProgressIndicator(),
                if (store.error != null)
                  MaterialBanner(
                    content: Text(store.error!),
                    actions: [
                      TextButton(
                        onPressed: store.busy ? null : store.load,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: store.busy
                          ? null
                          : () => _edit(context, current),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Editar reporte'),
                    ),
                    OutlinedButton.icon(
                      onPressed: store.busy
                          ? null
                          : () => _delete(context, current),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Eliminar reporte'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          current.category.icon,
                          color: AppTheme.navy,
                          size: 28,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${current.id}  ·  ${current.formattedDate}',
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                        const SizedBox(height: 6),
                        Text(current.title, style: text.headlineMedium),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: StatusBadge(
                            key: ValueKey(current.status),
                            status: current.status,
                          ),
                        ),
                        const Divider(height: 24),
                        _Metadata(
                          icon: Icons.category_outlined,
                          label: 'Categoría',
                          value: current.category.label,
                        ),
                        _Metadata(
                          icon: Icons.place_outlined,
                          label: 'Ubicación',
                          value: current.location,
                        ),
                        _Metadata(
                          icon: Icons.flag_outlined,
                          label: 'Prioridad',
                          value: current.priority.label,
                        ),
                        const SizedBox(height: 12),
                        Text('Descripción', style: text.titleMedium),
                        const SizedBox(height: 4),
                        Text(current.description),
                      ],
                    ),
                  ),
                ),
                if (current.hasPhoto) ...[
                  const SizedBox(height: 16),
                  for (final evidence in current.evidence)
                    RemoteEvidence(
                      key: ValueKey(evidence.id),
                      evidence: evidence,
                      repository: store.repository,
                    ),
                ],
                const SizedBox(height: 20),
                Text('Seguimiento del reporte', style: text.titleLarge),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        for (final event in store.eventsFor(current.databaseId))
                          ListTile(
                            leading: Icon(
                              event.status.icon,
                              color: event.status.color,
                            ),
                            title: Text(event.status.label),
                            subtitle: Text(
                              '${formatDate(event.date)} · ${TimeOfDay.fromDateTime(event.date.toLocal()).format(context)}',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Actualizar estado',
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<ReportStatus>(
                      isExpanded: true,
                      value: current.status,
                      items: [
                        for (final status in store.statuses)
                          DropdownMenuItem(
                            value: status,
                            child: Text(status.label),
                          ),
                      ],
                      onChanged: store.busy
                          ? null
                          : (status) {
                              if (status != null && status != current.status) {
                                _change(context, status);
                              }
                            },
                    ),
                  ),
                ),
                if (store.busy)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Regresar'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Metadata extends StatelessWidget {
  const _Metadata({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label, value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.navy),
        const SizedBox(width: 8),
        Expanded(child: Text('$label · $value')),
      ],
    ),
  );
}
