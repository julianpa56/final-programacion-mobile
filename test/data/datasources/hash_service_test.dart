import 'package:flutter_test/flutter_test.dart';
import 'package:dolar_app/data/datasources/hash_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const hashService = HashService(rounds: 4);

  group('HashService (BCrypt en Isolate)', () {
    test('hashea y verifica contraseña válida correctamente', () async {
      const password = 'miPasswordSegura123';
      final hash = await hashService.hashearPassword(password);

      expect(hash, isNotEmpty);
      expect(hash, isNot(equals(password)));

      final esValida = await hashService.verificarPassword(password, hash);
      expect(esValida, isTrue);

      final esInvalida =
          await hashService.verificarPassword('otraPasswordIncorrecta', hash);
      expect(esInvalida, isFalse);
    });

    test('rechaza contraseñas con menos de 6 caracteres', () {
      expect(
        () => hashService.hashearPassword('12345'),
        throwsA(isA<PasswordInvalidaException>()),
      );
    });

    test('rechaza contraseñas con más de 72 caracteres (límite BCrypt)', () {
      final passLarga = 'A' * 73;
      expect(
        () => hashService.hashearPassword(passLarga),
        throwsA(isA<PasswordInvalidaException>()),
      );
    });

    test('acepta contraseña en el límite de 72 caracteres exactos', () async {
      final passLimite = 'B' * 72;
      final hash = await hashService.hashearPassword(passLimite);
      final coincide = await hashService.verificarPassword(passLimite, hash);
      expect(coincide, isTrue);
    });
  });
}

