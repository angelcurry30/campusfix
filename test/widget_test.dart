import 'package:campusfix/main.dart';
import 'package:campusfix/providers/report_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/test_backend.dart';

void main() {
  test('Contrato HTTP del repositorio y catálogos dinámicos', () async {
    final backend = TestBackend();
    addTearDown(backend.client.dispose);
    final snapshot = await backend.repository.load();
    expect(snapshot.reports.single.databaseId, 1);
    expect(snapshot.statuses.last.code, 'scheduled');
    expect(
      backend.requests
          .firstWhere((r) => r.url.path.endsWith('/prioridades'))
          .url
          .queryParameters['order'],
      startsWith('orden.asc'),
    );
  });
  test(
    'Un fallo de conexión permite reintentar sin cargar datos simulados',
    () async {
      final backend = TestBackend()..offline = true;
      final store = ReportStore(backend.repository);
      addTearDown(store.dispose);
      addTearDown(backend.client.dispose);
      await store.load();
      expect(store.loaded, isFalse);
      expect(store.reports, isEmpty);
      expect(store.error, isNotNull);
      backend.offline = false;
      await store.load();
      expect(store.loaded, isTrue);
      expect(store.error, isNull);
      expect(store.reports.single.title, 'Silla registrada en el servidor');
      expect(store.statuses.last.code, 'scheduled');
    },
  );
  test(
    'Los avisos conservan el estado histórico después de cambiar el reporte',
    () async {
      final backend = TestBackend();
      addTearDown(backend.client.dispose);
      final store = ReportStore(backend.repository);
      addTearDown(store.dispose);
      await store.load();
      await store.changeStatus(store.reports.single.id, store.statuses.last);
      expect(store.reports.single.status.code, 'scheduled');
      expect(store.notices.last.report.status.code, 'received');
      expect(store.notices.first.report.status.code, 'scheduled');
      await store.markAllRead();
      final reloaded = await backend.repository.load();
      expect(reloaded.notices.every((n) => n.read), isTrue);
    },
  );
  testWidgets(
    'El error de carga ofrece reintento y conserva navegación móvil',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final backend = TestBackend()..offline = true;
      addTearDown(() => tester.runAsync(backend.client.dispose));
      await tester.pumpWidget(CampusFixApp(repository: backend.repository));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continuar como invitado'));
      await tester.tap(find.text('Continuar como invitado'));
      await tester.pumpAndSettle();
      expect(find.text('Reintentar'), findsOneWidget);
      backend.offline = false;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Resumen de reportes'), findsOneWidget);
      await tester.tap(find.text('Reportes'));
      await tester.pumpAndSettle();
      expect(find.text('Silla registrada en el servidor'), findsOneWidget);
      expect(find.text('Programado'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
