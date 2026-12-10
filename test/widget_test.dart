import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dolar_app/app.dart';
import 'package:dolar_app/application/providers.dart';
import 'package:dolar_app/data/datasources/almacenamiento_seguro.dart';
import 'package:dolar_app/data/datasources/hash_service.dart';
import 'package:dolar_app/data/db/app_database.dart';

void main() {
  testWidgets('DolarApp en primer arranque muestra pantalla de consentimiento',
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

    // En el primer arranque debe exigir consentimiento
    expect(
      find.text('Permiso de conexión a DolarApi.com'),
      findsOneWidget,
    );
    expect(
      find.text('Permitir conexión a DolarApi.com'),
      findsOneWidget,
    );

    // Al tocar permitir, avanza a la pantalla de login
    await tester.tap(find.text('Permitir conexión a DolarApi.com'));
    await tester.pumpAndSettle();

    expect(find.text('Control Dólar'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('¿No tenés cuenta? Registrate acá'), findsOneWidget);
  });
}
