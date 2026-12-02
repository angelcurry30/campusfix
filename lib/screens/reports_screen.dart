import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../widgets/empty_state.dart';
import '../widgets/report_card.dart';
import '../widgets/screen_content.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.reports,
    required this.statuses,
    required this.onNew,
    required this.onReport,
    required this.onRefresh,
  });
  final List<ReportModel> reports;
  final List<ReportStatus> statuses;
  final VoidCallback onNew;
  final ValueChanged<ReportModel> onReport;
  final Future<void> Function() onRefresh;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _search = TextEditingController();
  String _query = '';
  ReportStatus? _filter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // La búsqueda acepta consultas con y sin acentos.
  String _normalize(String text) {
    const accented = 'áéíóúü';
    const plain = 'aeiouu';
    var result = text.toLowerCase().trim();
    for (var i = 0; i < accented.length; i++) {
      result = result.replaceAll(accented[i], plain[i]);
    }
    return result;
  }

  void _clearFilters() {
    _search.clear();
    setState(() {
      _query = '';
      _filter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final matches = widget.reports
        .where(
          (report) =>
              (_filter == null || report.status == _filter) &&
              [
                report.title,
                report.category.label,
                report.location,
              ].any((field) => _normalize(field).contains(_query)),
        )
        .toList();
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: ScreenContent.padding,
        itemCount: matches.isEmpty ? 2 : matches.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _search,
                  onChanged: (value) =>
                      setState(() => _query = _normalize(value)),
                  decoration: InputDecoration(
                    labelText: 'Buscar reportes',
                    hintText: 'Título, categoría o ubicación',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Borrar búsqueda',
                            onPressed: () {
                              _search.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.clear),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  children: [
                    for (final status in <ReportStatus?>[
                      null,
                      ...widget.statuses,
                    ])
                      ChoiceChip(
                        label: Text(switch (status?.code) {
                          null => 'Todos',
                          'received' => 'Recibidos',
                          'resolved' => 'Resueltos',
                          _ => status!.label,
                        }),
                        selected: _filter == status,
                        onSelected: (_) => setState(() => _filter = status),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: widget.onNew,
                  icon: const Icon(Icons.add),
                  label: const Text('Crear nuevo reporte'),
                ),
                const SizedBox(height: 14),
                Text(
                  matches.length == 1
                      ? '1 reporte'
                      : '${matches.length} reportes',
                ),
                const SizedBox(height: 8),
              ],
            );
          }
          if (matches.isEmpty) {
            return Column(
              children: [
                EmptyState(
                  title: widget.reports.isEmpty
                      ? 'Todavía no hay reportes'
                      : 'No encontramos reportes',
                  message: widget.reports.isEmpty
                      ? 'Crea el primer reporte para registrar una incidencia.'
                      : 'Prueba con otra búsqueda o cambia el filtro.',
                ),
                if (widget.reports.isNotEmpty)
                  OutlinedButton(
                    onPressed: _clearFilters,
                    child: const Text('Limpiar filtros'),
                  ),
              ],
            );
          }
          final report = matches[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ReportCard(
              report: report,
              onTap: () => widget.onReport(report),
            ),
          );
        },
      ),
    );
  }
}
