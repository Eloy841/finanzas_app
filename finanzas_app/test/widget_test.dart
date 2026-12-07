// Prueba de widgets de "Mis finanzas".
//
// Reemplaza la prueba del contador que genera Flutter por defecto. Simula a
// una persona usuaria: registra un gasto, lo abre desde el Historial, cambia
// su cantidad y comprueba que se actualice el mismo registro (sin duplicarlo).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:finanzas_app/main.dart';
import 'package:finanzas_app/store.dart';

void main() {
  late Directory directory;
  late FinanceStore store;

  // Antes de cada prueba: crea una carpeta temporal y abre las cajas de Hive
  // ahí, para no tocar los datos reales del dispositivo.
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('finanzas_ui_');
    Hive.init(directory.path);
    store = FinanceStore(
      await Hive.openBox('ui_movements'),
      await Hive.openBox('ui_settings'),
    );
  });

  // Después de cada prueba: cierra Hive y borra la carpeta temporal.
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  testWidgets('Registra un gasto y permite editarlo desde el historial', (
    tester,
  ) async {
    // Construye la app con el repositorio de prueba y dibuja el primer cuadro.
    await tester.pumpWidget(FinanceApp(store: store));

    // Toca el botón "+" (identificado por su tooltip) para abrir el formulario.
    await tester.tap(find.byTooltip('Nuevo movimiento'));
    await tester.pumpAndSettle();

    // Escribe la cantidad y la descripción.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cantidad en USD'),
      '85.00',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Descripción (opcional)'),
      'Compra',
    );

    // Guarda. Hive escribe de forma asíncrona, por eso se usa runAsync y se
    // espera el evento de cambio de la caja antes de continuar.
    await tester.runAsync(() async {
      final changed = store.movements.watch().first;
      await tester.tap(find.text('Guardar'));
      await changed;
      await store.movements.flush();
    });
    await tester.pumpAndSettle();

    // Verifica que se guardó un solo movimiento de 85.00 (8500 centavos).
    expect(store.all.single.cents, 8500);

    // Abre el Historial y toca el movimiento para editarlo.
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentación · \$85.00'));
    await tester.pumpAndSettle();

    // Comprueba que se abrió el formulario en modo edición.
    expect(find.text('Editar movimiento'), findsOneWidget);

    // Cambia la cantidad a 90.00 y guarda de nuevo.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cantidad en USD'),
      '90.00',
    );
    await tester.runAsync(() async {
      final changed = store.movements.watch().first;
      await tester.tap(find.text('Guardar'));
      await changed;
      await store.movements.flush();
    });
    await tester.pumpAndSettle();

    // Verifica que cambió el importe y que NO se creó un registro duplicado.
    expect(store.all.single.cents, 9000);
    expect(store.all.length, 1);

    // Retira la app del árbol para dejar limpia la prueba.
    await tester.pumpWidget(const SizedBox());
  });
}
