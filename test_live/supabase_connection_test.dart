import 'package:campusfix/config/supabase_config.dart';
import 'package:campusfix/services/supabase_report_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Prueba de servicio sobre la base académica, ejecutada sin dispositivo móvil.
void main() {
  test(
    'Supabase real: CRUD completo, persistencia, avisos y Storage',
    () async {
      SupabaseConfig.validate();
      final client = SupabaseClient(SupabaseConfig.url, SupabaseConfig.key);
      addTearDown(client.dispose);
      final repo = SupabaseReportRepository(client);
      final before = await repo.load();
      expect(before.categories.length, greaterThanOrEqualTo(10));
      expect(before.priorities.length, greaterThanOrEqualTo(10));
      expect(before.statuses.length, greaterThanOrEqualTo(10));
      expect(before.locations.length, greaterThanOrEqualTo(10));
      expect(before.priorities.first.code, 'unclassified');
      expect(before.statuses.first.code, 'received');
      expect(
        before.reports.first.databaseId,
        greaterThanOrEqualTo(before.reports.last.databaseId),
      );
      expect(before.reports.length, greaterThanOrEqualTo(12));
      final fixture = before.reports
          .firstWhere((r) => r.evidence.isNotEmpty)
          .evidence
          .first;
      expect(Uri.parse(await repo.evidenceUrl(fixture)).scheme, 'https');
      final title =
          'Prueba integración ${DateTime.now().microsecondsSinceEpoch}';
      final created = await repo.create(
        title: title,
        description: 'Registro temporal de verificación de fase 3.',
        categoryCode: before.categories.first.code,
        priorityCode: before.priorities.first.code,
        locationId: before.locations.firstWhere((l) => !l.requiresDetail).id,
      );
      try {
        final other = before.locations.firstWhere((l) => l.requiresDetail);
        final edited = await repo.update(
          created.databaseId,
          title: '$title editado',
          description: 'Descripción editada y persistida.',
          categoryCode: before.categories.last.code,
          priorityCode: before.priorities.last.code,
          locationId: other.id,
          locationDetail: 'Pasillo de verificación temporal',
        );
        expect(edited.title, '$title editado');
        expect(edited.description, 'Descripción editada y persistida.');
        expect(edited.locationDetail, 'Pasillo de verificación temporal');
        expect(edited.createdAt, created.createdAt);
        final anotherClient = SupabaseClient(
          SupabaseConfig.url,
          SupabaseConfig.key,
        );
        try {
          final restored = await SupabaseReportRepository(anotherClient).load();
          expect(
            restored.reports.any(
              (r) =>
                  r.databaseId == created.databaseId &&
                  r.title == '$title editado' &&
                  r.description == edited.description &&
                  r.locationDetail == edited.locationDetail,
            ),
            isTrue,
          );
        } finally {
          await anotherClient.dispose();
        }
        final updated = await repo.changeStatus(created.databaseId, 'review');
        expect(updated.status.code, 'review');
        final after = await repo.load();
        final notice = after.notices.firstWhere(
          (n) => n.report.databaseId == created.databaseId,
        );
        await repo.markRead(notice.id);
        final read = await repo.load();
        expect(read.notices.firstWhere((n) => n.id == notice.id).read, isTrue);
        expect(
          read.events.where((e) => e.reportId == created.databaseId),
          hasLength(2),
        );
      } finally {
        await repo.delete(created.databaseId);
      }
      final finalData = await repo.load();
      expect(finalData.reports.length, before.reports.length);
      expect(
        finalData.reports.any((r) => r.databaseId == created.databaseId),
        isFalse,
      );
      expect(finalData.notices.length, before.notices.length);
      expect(finalData.events.length, before.events.length);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
