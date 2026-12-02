import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../providers/report_store.dart';
import '../theme/app_theme.dart';
import '../widgets/screen_content.dart';
import '../widgets/empty_state.dart';
import '../services/data_error_message.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.store});
  final ReportStore store;
  Future<void> _save(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lectura de avisos guardada')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              dataErrorMessage(
                error,
                'No se pudo guardar la lectura del aviso. Inténtalo de nuevo.',
              ),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Notificaciones'),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(3),
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => store.busy || store.loading
              ? const LinearProgressIndicator()
              : const SizedBox(height: 3),
        ),
      ),
    ),
    body: ScreenContent(
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final notices = store.notices;
          if (!store.loaded && store.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!store.loaded && store.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(store.error!, textAlign: TextAlign.center),
                  ),
                  ElevatedButton(
                    onPressed: store.load,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: store.load,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: ScreenContent.padding,
              itemCount: notices.isEmpty ? 2 : notices.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              store.unread == 1
                                  ? '1 aviso sin leer'
                                  : '${store.unread} avisos sin leer',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            OutlinedButton(
                              onPressed: store.unread == 0 || store.busy
                                  ? null
                                  : () => _save(context, store.markAllRead),
                              child: const Text('Marcar todas como leídas'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }
                if (notices.isEmpty) {
                  return const EmptyState(
                    title: 'Todavía no hay notificaciones',
                    message:
                        'Aquí aparecerán los avisos de registro y seguimiento.',
                    icon: Icons.notifications_none,
                  );
                }
                final notice = notices[index - 1];
                final status = notice.report.status;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      tileColor: notice.read ? null : const Color(0xFFEBF4FF),
                      leading: Icon(status.icon, color: status.color),
                      title: Text(
                        notice.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${notice.report.id} · ${notice.report.title}\n${formatDate(notice.date)} · ${notice.read ? 'Leída' : 'Sin leer'}',
                        style: const TextStyle(color: AppTheme.muted),
                      ),
                      trailing: notice.read
                          ? const Icon(Icons.done, semanticLabel: 'Leída')
                          : const Icon(
                              Icons.circle,
                              size: 11,
                              color: AppTheme.navy,
                              semanticLabel: 'Sin leer',
                            ),
                      onTap: notice.read || store.busy
                          ? null
                          : () => _save(context, () => store.markRead(notice)),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    ),
  );
}
