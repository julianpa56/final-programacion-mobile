import 'package:flutter_test/flutter_test.dart';
import 'package:dolar_app/data/datasources/jwt_service.dart';

void main() {
  const claveSecreta = 'clave_secreta_de_prueba_para_firmar_jwt_12345';
  const otraClave = 'otra_clave_completamente_diferente_987654321';

  group('JwtService (HS256 local y vigencia)', () {
    test('genera y valida token JWT con claims completos', () {
      final ahora = DateTime(2026, 11, 10, 12, 0, 0);
      final jwtService = JwtService(reloj: () => ahora);

      final token = jwtService.generarToken(
        usuarioId: 42,
        email: 'usuario@facultad.edu.ar',
        nombre: 'Estudiante',
        claveSecreta: claveSecreta,
      );

      expect(token, isNotEmpty);

      final datos = jwtService.validarToken(
        token: token,
        claveSecreta: claveSecreta,
      );

      expect(datos.usuarioId, equals(42));
      expect(datos.email, equals('usuario@facultad.edu.ar'));
      expect(datos.nombre, equals('Estudiante'));
      expect(datos.expiraEn, isNotNull);
    });

    test('rechaza token firmado con otra clave secreta', () {
      final ahora = DateTime(2026, 11, 10, 12, 0, 0);
      final jwtService = JwtService(reloj: () => ahora);

      final token = jwtService.generarToken(
        usuarioId: 10,
        email: 'test@mail.com',
        claveSecreta: claveSecreta,
      );

      expect(
        () => jwtService.validarToken(
          token: token,
          claveSecreta: otraClave,
        ),
        throwsA(isA<TokenInvalidoException>()),
      );
    });

    test('acepta token dentro del período de vigencia de 2 horas', () {
      var tiempoActual = DateTime(2026, 11, 10, 12, 0, 0);
      final jwtService = JwtService(reloj: () => tiempoActual);

      final token = jwtService.generarToken(
        usuarioId: 10,
        email: 'test@mail.com',
        claveSecreta: claveSecreta,
      );

      // Avanzamos 1 hora y 59 minutos
      tiempoActual = tiempoActual.add(const Duration(hours: 1, minutes: 59));

      final datos = jwtService.validarToken(
        token: token,
        claveSecreta: claveSecreta,
      );
      expect(datos.usuarioId, equals(10));
    });

    test('rechaza token cuando el reloj avanza más allá de las 2 horas', () {
      var tiempoActual = DateTime(2026, 11, 10, 12, 0, 0);
      final jwtService = JwtService(reloj: () => tiempoActual);

      final token = jwtService.generarToken(
        usuarioId: 10,
        email: 'test@mail.com',
        claveSecreta: claveSecreta,
      );

      // Avanzamos 2 horas y 1 segundo
      tiempoActual = tiempoActual.add(const Duration(hours: 2, seconds: 1));

      expect(
        () => jwtService.validarToken(
          token: token,
          claveSecreta: claveSecreta,
        ),
        throwsA(isA<TokenInvalidoException>()),
      );
    });
  });
}

