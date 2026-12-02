import 'package:campusfix/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/test_backend.dart';

void main() {
  testWidgets(
    'Formulario conserva campos si Supabase rechaza el envío y guarda al reintentar',
    (tester) async {
      tester.view.physicalSize = const Size(620, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final backend = TestBackend();
      addTearDown(() => tester.runAsync(backend.client.dispose));
      await tester.pumpWidget(CampusFixApp(repository: backend.repository));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar como invitado'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Crear nuevo reporte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enviar reporte'));
      await tester.pumpAndSettle();
      expect(find.text('Completa este campo'), findsNWidgets(2));
      expect(find.text('Selecciona una opción'), findsNWidgets(3));
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Mesa en biblioteca');
      await tester.enterText(fields.at(1), 'La mesa tiene una pata suelta.');
      final menus = find.byWidgetPredicate((w) => w is DropdownButtonFormField);
      for (final (index, label) in [
        'Mobiliario',
        'Edificio A',
        'Alta',
      ].indexed) {
        await tester.tap(menus.at(index));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }
      backend.rejectWrites = true;
      await tester.tap(find.text('Enviar reporte'));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo reporte'), findsOneWidget);
      expect(find.text('Mesa en biblioteca'), findsOneWidget);
      expect(backend.reports, hasLength(1));
      backend.rejectWrites = false;
      await tester.tap(find.text('Enviar reporte'));
      await tester.pumpAndSettle();
      expect(find.text('Detalle del reporte'), findsOneWidget);
      expect(find.text('Mesa en biblioteca'), findsOneWidget);
      expect(backend.reports, hasLength(2));
      expect(backend.requests.where((r) => r.method == 'POST'), hasLength(2));
      expect(tester.takeException(), isNull);
    },
  );
}
