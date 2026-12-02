import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:campusfix/main.dart';
import 'package:campusfix/providers/report_store.dart';
import 'package:campusfix/screens/reports_screen.dart';
import 'package:campusfix/services/data_error_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/test_backend.dart';

const captureEvidence = bool.fromEnvironment('CAPTURE_EVIDENCE');
final evidenceBoundary = GlobalKey();
Future<void> capture(WidgetTester tester, String name) async {
  if (!captureEvidence) return;
  await tester.pumpAndSettle();
  final boundary =
      evidenceBoundary.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('docs/fase-4-5/capturas/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> openReport(WidgetTester tester, TestBackend backend) async {
  tester.view.physicalSize = const Size(620, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(() => tester.runAsync(backend.client.dispose));
  if (captureEvidence) {
    await tester.runAsync(() async {
      final font = FontLoader('Roboto');
      font.addFont(
        Future.value(
          ByteData.sublistView(
            await File('C:/Windows/Fonts/arial.ttf').readAsBytes(),
          ),
        ),
      );
      font.addFont(
        Future.value(
          ByteData.sublistView(
            await File('C:/Windows/Fonts/arialbd.ttf').readAsBytes(),
          ),
        ),
      );
      await font.load();
      final fallback = FontLoader('Ahem');
      fallback.addFont(
        Future.value(
          ByteData.sublistView(
            await File('C:/Windows/Fonts/arial.ttf').readAsBytes(),
          ),
        ),
      );
      fallback.addFont(
        Future.value(
          ByteData.sublistView(
            await File('C:/Windows/Fonts/arialbd.ttf').readAsBytes(),
          ),
        ),
      );
      await fallback.load();
      final icons = FontLoader('MaterialIcons');
      icons.addFont(
        Future.value(
          ByteData.sublistView(
            await File(
              'C:/src/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
            ).readAsBytes(),
          ),
        ),
      );
      await icons.load();
    });
  }
  await tester.pumpWidget(
    RepaintBoundary(
      key: evidenceBoundary,
      child: CampusFixApp(repository: backend.repository),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Continuar como invitado'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Silla registrada en el servidor'));
  await tester.tap(find.text('Silla registrada en el servidor'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Editar precarga, exige detalle de ubicación y evita duplicar guardados',
    (tester) async {
      final backend = TestBackend();
      await openReport(tester, backend);
      await tester.tap(find.text('Editar reporte'));
      await tester.pumpAndSettle();
      expect(find.text('Silla registrada en el servidor'), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Mesa actualizada');
      await tester.enterText(fields.at(1), 'Descripción actualizada.');
      final menus = find.byWidgetPredicate((w) => w is DropdownButtonFormField);
      await tester.tap(menus.at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Otra ubicación').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Guardar cambios'));
      await tester.tap(find.text('Guardar cambios'));
      await tester.pumpAndSettle();
      expect(find.text('Completa este campo'), findsOneWidget);
      expect(backend.requests.where((r) => r.method == 'PATCH'), isEmpty);
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Pasillo del auditorio',
      );
      backend.rejectWrites = true;
      await tester.ensureVisible(find.text('Guardar cambios'));
      await tester.tap(find.text('Guardar cambios'));
      await tester.pumpAndSettle();
      expect(find.text('Mesa actualizada'), findsOneWidget);
      expect(
        find.text('No tienes permiso para completar esta operación.'),
        findsOneWidget,
      );
      expect(
        backend.reports.single['titulo'],
        'Silla registrada en el servidor',
      );
      backend.rejectWrites = false;
      backend.writeGate = Completer<void>();
      await tester.tap(find.text('Guardar cambios'));
      await tester.pump();
      expect(find.text('Guardando…'), findsOneWidget);
      final writes = backend.requests.where((r) => r.method == 'PATCH').length;
      final button = find.widgetWithText(ElevatedButton, 'Guardando…');
      expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
      backend.writeGate!.complete();
      await tester.pumpAndSettle();
      expect(
        backend.requests.where((r) => r.method == 'PATCH'),
        hasLength(writes),
      );
      expect(find.text('Detalle del reporte'), findsOneWidget);
      expect(find.text('Mesa actualizada'), findsOneWidget);
      expect(
        backend.reports.single['ubicacion_detalle'],
        'Pasillo del auditorio',
      );
      expect(backend.reports.single['descripcion'], 'Descripción actualizada.');
      expect(backend.reports.single['id'], 1);
      expect(backend.events, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Cancelar no borra; fallo conserva el reporte; confirmar actualiza la lista',
    (tester) async {
      final backend = TestBackend();
      await openReport(tester, backend);
      await tester.tap(find.text('Eliminar reporte'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await capture(tester, '05_dialogo_prueba_flutter');
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(backend.requests.where((r) => r.method == 'DELETE'), isEmpty);
      backend.rejectWrites = true;
      await tester.tap(find.text('Eliminar reporte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar definitivamente'));
      await tester.pumpAndSettle();
      expect(backend.reports, hasLength(1));
      expect(find.text('Detalle del reporte'), findsOneWidget);
      backend.rejectWrites = false;
      await tester.tap(find.text('Eliminar reporte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar definitivamente'));
      await tester.pumpAndSettle();
      expect(backend.reports, isEmpty);
      expect(backend.events, isEmpty);
      expect(backend.notices, isEmpty);
      expect(find.text('Detalle del reporte'), findsNothing);
      await tester.tap(find.text('Reportes'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Todavía no hay reportes'));
      expect(find.text('Todavía no hay reportes'), findsOneWidget);
      if (captureEvidence) {
        ScaffoldMessenger.of(
          tester.element(find.byType(ReportsScreen)),
        ).clearSnackBars();
        await tester.pumpAndSettle();
      }
      await capture(tester, '06_borrado_prueba_flutter');
      await tester.tap(find.byTooltip('Notificaciones'));
      await tester.pumpAndSettle();
      expect(find.text('Todavía no hay notificaciones'), findsOneWidget);
      expect(
        backend.requests
            .where((r) => r.method == 'DELETE')
            .every((r) => r.url.queryParameters['id'] == 'eq.1'),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'Un borrado confirmado se mantiene localmente aunque falle la recarga',
    () async {
      final backend = TestBackend();
      addTearDown(backend.client.dispose);
      final store = ReportStore(backend.repository);
      addTearDown(store.dispose);
      await store.load();
      final original = store.reports.single;
      backend.failReloadAfterDelete = true;
      await store.delete(original);
      expect(store.reports, isEmpty);
      expect(store.notices, isEmpty);
      expect(store.error, isNotNull);
    },
  );

  testWidgets('Estado vacío legible en móvil, horizontal y texto grande', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final size in [const Size(375, 812), const Size(812, 375)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(1.6),
              disableAnimations: true,
            ),
            child: Scaffold(
              body: ReportsScreen(
                reports: const [],
                statuses: const [],
                onNew: () {},
                onReport: (_) {},
                onRefresh: () async {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Todavía no hay reportes'));
      expect(find.text('Todavía no hay reportes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
  test('El timeout evita recomendar un segundo envío a ciegas', () {
    expect(
      dataErrorMessage(TimeoutException('timeout'), 'Error'),
      contains('Actualiza los reportes'),
    );
  });
}
