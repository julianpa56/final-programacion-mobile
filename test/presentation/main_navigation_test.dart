import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dolar_app/app.dart';
import 'package:dolar_app/application/auth_notifier.dart';
import 'package:dolar_app/application/providers.dart';
import 'package:dolar_app/data/datasources/almacenamiento_seguro.dart';
import 'package:dolar_app/data/datasources/hash_service.dart';
import 'package:dolar_app/data/db/app_database.dart';

void main() {
  testWidgets('Flujo completo: consentimiento -> login/sesión -> navegación principal con 5 destinos',
      (WidgetTester tester) async {
    final db = AppDatabase.paraPruebas(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureStorageProvider.overrideWithValue(MemoriaSecureStorage()),
          hashServiceProvider.overrideWithValue(const HashService(rounds: 4)),
        ],
        child: const DolarApp(),
      ),
    );

    await tester.pumpAndSettle();

    // 1. Consentimiento inicial
    expect(find.text('Permitir conexión a DolarApi.com'), findsOneWidget);
    await tester.tap(find.text('Permitir conexión a DolarApi.com'));
    await tester.pumpAndSettle();

    // 2. Pantalla de login
    expect(find.text('Iniciar sesión'), findsOneWidget);

    // 3. Registrar e iniciar sesión
    final context = tester.element(find.text('Iniciar sesión'));
    final container = ProviderScope.containerOf(context);

    await tester.runAsync(() async {
      await container.read(sesionNotifierProvider.notifier).registrar(
            nombre: 'Julián Inversor',
            email: 'julian@test.com',
            password: 'clave123',
          );
    });

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 4. Debe ingresar a la app autenticado y mostrar la barra de navegación principal
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Cotizaciones'), findsOneWidget);
    expect(find.text('Histórico'), findsOneWidget);
    expect(find.text('Operaciones'), findsOneWidget);
    expect(find.text('Inversiones'), findsOneWidget);

    // Navegar a la pestaña Cotizaciones
    await tester.tap(find.text('Cotizaciones'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Cotizaciones en vivo'), findsOneWidget);

    // Navegar a la pestaña Histórico
    await tester.tap(find.text('Histórico'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Histórico de cotizaciones'), findsOneWidget);

    // Navegar a la pestaña Operaciones
    await tester.tap(find.text('Operaciones'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Mis operaciones'), findsOneWidget);

    // Navegar a la pestaña Inversiones
    await tester.tap(find.text('Inversiones'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Mis tenencias e inversiones'), findsOneWidget);
  });
}
