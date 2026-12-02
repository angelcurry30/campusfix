import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../providers/report_store.dart';
import '../services/repository_scope.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/screen_content.dart';
import 'home_screen.dart';
import 'new_report_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'report_detail_screen.dart';
import 'reports_screen.dart';

class CampusShell extends StatefulWidget {
  const CampusShell({super.key, required this.guest});
  final bool guest;

  @override
  State<CampusShell> createState() => _CampusShellState();
}

class _CampusShellState extends State<CampusShell> {
  late final ReportStore _store;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _store = ReportStore(RepositoryScope.read(context));
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() => _tab = index);

  void _openReport(ReportModel report) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportDetailScreen(report: report, store: _store),
      ),
    );
  }

  void _notifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(store: _store),
      ),
    );
  }

  Future<void> _newReport() async {
    final report = await Navigator.of(context).push<ReportModel>(
      MaterialPageRoute<ReportModel>(
        builder: (_) => NewReportScreen(store: _store),
      ),
    );
    if (!mounted || report == null) return;
    _openReport(report);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          const CampusMark(size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                const ['CampusFix', 'Mis reportes', 'Mi perfil'][_tab],
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Actualizar datos',
          onPressed: () => _store.load(),
          icon: const Icon(Icons.refresh),
        ),
        IconButton(
          tooltip: 'Notificaciones',
          onPressed: _notifications,
          icon: ListenableBuilder(
            listenable: _store,
            builder: (context, _) => Badge.count(
              count: _store.unread,
              isLabelVisible: _store.unread > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Mi perfil',
          onPressed: () => _select(2),
          icon: const CircleAvatar(
            radius: 15,
            child: Text('EC', style: TextStyle(fontSize: 11)),
          ),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: ScreenContent(
      child: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (!_store.loaded) {
            return Center(
              child: _store.loading
                  ? const CircularProgressIndicator(
                      semanticsLabel: 'Consultando reportes',
                    )
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _store.error ?? 'No hay datos disponibles.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _store.load(),
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
            );
          }
          return Column(
            children: [
              if (_store.loading) const LinearProgressIndicator(),
              if (_store.error != null)
                MaterialBanner(
                  content: Text(_store.error!),
                  actions: [
                    TextButton(
                      onPressed: () => _store.load(),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              Expanded(
                child: IndexedStack(
                  index: _tab,
                  children: [
                    HomeScreen(
                      store: _store,
                      guest: widget.guest,
                      onNew: _newReport,
                      onReports: () => _select(1),
                      onProfile: () => _select(2),
                      onNotifications: _notifications,
                      onReport: _openReport,
                    ),
                    ReportsScreen(
                      onRefresh: _store.load,
                      reports: _store.reports,
                      statuses: _store.statuses,
                      onNew: _newReport,
                      onReport: _openReport,
                    ),
                    ProfileScreen(
                      store: _store,
                      onReports: () => _select(1),
                      onNotifications: _notifications,
                      onLogout: () {
                        ScaffoldMessenger.of(context).clearSnackBars();
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
    bottomNavigationBar: BottomNavBar(index: _tab, onSelect: _select),
  );
}
