import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification_model.dart';
import '../models/report_model.dart';
import 'report_repository.dart';

/// Único lugar que conoce nombres de tablas, relaciones y consultas.
class SupabaseReportRepository implements ReportRepository {
  SupabaseReportRepository(this.client);
  final SupabaseClient client;
  static const reportColumns =
      '*,categorias(*),prioridades(*),estados_reporte(*),ubicaciones(*),evidencias(*)';
  static const timeout = Duration(seconds: 20);
  Future<List<Map<String, dynamic>>> _all(
    String table,
    String columns,
    String order,
  ) async {
    final rows = <Map<String, dynamic>>[];
    for (var offset = 0; ; offset += 500) {
      final page = await client
          .from(table)
          .select(columns)
          .order(order, ascending: true)
          .range(offset, offset + 499)
          .timeout(timeout);
      rows.addAll(page);
      if (page.length < 500) return rows;
    }
  }

  @override
  Future<CampusSnapshot> load() async {
    final rows = await Future.wait([
      _all('categorias', '*', 'codigo'),
      _all('prioridades', '*', 'orden'),
      _all('estados_reporte', '*', 'orden'),
      _all('ubicaciones', '*', 'id'),
      _all('reportes', reportColumns, 'id'),
      _all('historial_estados', '*,estados_reporte(*)', 'id'),
      _all('notificaciones', '*', 'id'),
    ]);
    final reports = rows[4]
        .map(ReportModel.fromJson)
        .toList()
        .reversed
        .toList();
    final byId = {for (final report in reports) report.databaseId: report};
    final events = rows[5]
        .map(
          (row) => ReportEvent(
            id: row['id'] as int,
            reportId: row['reporte_id'] as int,
            status: CatalogItem.fromJson(
              row['estados_reporte'] as Map<String, dynamic>,
            ),
            date: DateTime.parse(row['registrado_en'] as String),
          ),
        )
        .toList();
    final byEvent = {for (final event in events) event.id: event};
    final notices = <CampusNotice>[];
    for (final row in rows[6].reversed) {
      final event = byEvent[row['historial_id']];
      final report = event == null ? null : byId[event.reportId];
      if (event == null || report == null) continue;
      notices.add(
        CampusNotice(
          id: row['id'] as int,
          report: report.withStatus(event.status),
          date: DateTime.parse(row['creado_en'] as String),
          read: row['leida_en'] != null,
        ),
      );
    }
    return CampusSnapshot(
      categories: rows[0].map(CatalogItem.fromJson).toList(),
      priorities: rows[1].map(CatalogItem.fromJson).toList(),
      statuses: rows[2].map(CatalogItem.fromJson).toList(),
      locations: rows[3].map(CampusLocation.fromJson).toList(),
      reports: reports,
      notices: notices,
      events: events,
    );
  }

  @override
  Future<ReportModel> create({
    required String title,
    required String description,
    required String categoryCode,
    required String priorityCode,
    required int locationId,
    String? locationDetail,
  }) async {
    final row = await client
        .from('reportes')
        .insert({
          'titulo': title.trim(),
          'descripcion': description.trim(),
          'categoria_codigo': categoryCode,
          'prioridad_codigo': priorityCode,
          'ubicacion_id': locationId,
          'ubicacion_detalle': locationDetail?.trim(),
        })
        .select(reportColumns)
        .single()
        .timeout(timeout);
    return ReportModel.fromJson(row);
  }

  @override
  Future<ReportModel> changeStatus(int id, String statusCode) async {
    final row = await client
        .from('reportes')
        .update({'estado_codigo': statusCode})
        .eq('id', id)
        .select(reportColumns)
        .single()
        .timeout(timeout);
    return ReportModel.fromJson(row);
  }

  @override
  Future<ReportModel> update(
    int id, {
    required String title,
    required String description,
    required String categoryCode,
    required String priorityCode,
    required int locationId,
    String? locationDetail,
  }) async {
    final row = await client
        .from('reportes')
        .update({
          'titulo': title.trim(),
          'descripcion': description.trim(),
          'categoria_codigo': categoryCode,
          'prioridad_codigo': priorityCode,
          'ubicacion_id': locationId,
          'ubicacion_detalle': locationDetail?.trim(),
        })
        .eq('id', id)
        .select(reportColumns)
        .single()
        .timeout(timeout);
    return ReportModel.fromJson(row);
  }

  @override
  Future<void> delete(int id) async {
    // PostgreSQL elimina también metadatos de evidencias, historial y avisos.
    // Los fixtures de imagen del bucket se conservan como material de prueba.
    await client
        .from('reportes')
        .delete()
        .eq('id', id)
        .select('id')
        .timeout(timeout);
  }

  @override
  Future<void> markRead(int? noticeId) async {
    final query = client.from('notificaciones').update({
      'leida_en': DateTime.now().toUtc().toIso8601String(),
    });
    if (noticeId == null) {
      await query.isFilter('leida_en', null).timeout(timeout);
    } else {
      await query.eq('id', noticeId).timeout(timeout);
    }
  }

  @override
  Future<String> evidenceUrl(ReportEvidence evidence) => client.storage
      .from(evidence.bucket)
      .createSignedUrl(evidence.path, 3600)
      .timeout(timeout);
}
