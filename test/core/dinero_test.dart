import 'package:flutter_test/flutter_test.dart';
import 'package:dolar_app/core/dinero.dart';
import 'package:dolar_app/core/formato.dart';

void main() {
  setUpAll(() async {
    await inicializarFormato();
  });

  group('Dinero Value Object', () {
    test('creación con centavos positivos, cero y negativos', () {
      const dPos = Dinero(150050);
      const dCero = Dinero.cero();
      const dNeg = Dinero(-5000);

      expect(dPos.centavos, equals(150050));
      expect(dPos.aMonto, equals(1500.50));
      expect(dPos.esPositivo, isTrue);

      expect(dCero.centavos, equals(0));
      expect(dCero.aMonto, equals(0.0));
      expect(dCero.esCero, isTrue);

      expect(dNeg.centavos, equals(-5000));
      expect(dNeg.aMonto, equals(-50.0));
      expect(dNeg.esNegativo, isTrue);
    });

    test('desdeMonto redondea correctamente al centavo más cercano', () {
      final d = Dinero.desdeMonto(1234.567);
      expect(d.centavos, equals(123457));

      final d2 = Dinero.desdeMonto(10.004);
      expect(d2.centavos, equals(1000));
    });

    test('operaciones aritméticas de suma, resta y negación', () {
      const a = Dinero(10050);
      const b = Dinero(2025);

      expect((a + b).centavos, equals(12075));
      expect((a - b).centavos, equals(8025));
      expect((-a).centavos, equals(-10050));
    });

    test('comparaciones de orden', () {
      const chico = Dinero(100);
      const grande = Dinero(200);

      expect(chico < grande, isTrue);
      expect(chico <= grande, isTrue);
      expect(grande > chico, isTrue);
      expect(grande >= chico, isTrue);
      expect(chico.compareTo(grande), lessThan(0));
    });

    test('igualdad y hashCode por valor', () {
      const a1 = Dinero(5000);
      const a2 = Dinero(5000);
      const b = Dinero(5001);

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1, isNot(equals(b)));
    });

    test('toString devuelve el valor de centavos como texto', () {
      expect(const Dinero(1250).toString(), equals('1250'));
    });
  });

  group('Función costoEnCentavos (redondeo half-up)', () {
    test('caso base exacto: 100 USD a 1500 ARS', () {
      // 100 USD = 10000 centavos
      // 1500 ARS = 150000 centavos
      // Costo = 150000 ARS = 15000000 centavos
      final resultado = costoEnCentavos(10000, 150000);
      expect(resultado, equals(15000000));
    });

    test('redondeo half-up hacia arriba en límite exacto .50', () {
      // c * p = 50 -> (50 + 50) ~/ 100 = 1
      expect(costoEnCentavos(1, 50), equals(1));
    });

    test('redondeo half-up hacia abajo debajo de .50', () {
      // c * p = 49 -> (49 + 50) ~/ 100 = 0
      expect(costoEnCentavos(1, 49), equals(0));
    });

    test('1 centavo a 150 centavos redondea a 2', () {
      // 1 * 150 + 50 = 200 ~/ 100 = 2
      expect(costoEnCentavos(1, 150), equals(2));
    });

    test('1 centavo a 149 centavos redondea a 1', () {
      // 1 * 149 + 50 = 199 ~/ 100 = 1
      expect(costoEnCentavos(1, 149), equals(1));
    });

    test('valores grandes no generan overflow de 64 bits', () {
      // 100.000 USD (10_000_000 c) a 2.000.000 ARS (200_000_000 c)
      // c * p = 2_000_000_000_000_000 (cabe sobradamente en int de 64 bits)
      final resultado = costoEnCentavos(10000000, 200000000);
      expect(resultado, equals(20000000000000));
    });
  });

  group('Formato en es-AR', () {
    test('pesos formatea con signo \$ y separador de miles y decimales', () {
      const dinero = Dinero(150050); // $1500.50
      final texto = Formato.pesos(dinero);
      // Puede contener espacio o espacio no divisible
      expect(texto.replaceAll('\u00A0', ' '), contains(r'$ 1.500,50'));
    });

    test('dolares formatea con USD', () {
      const dinero = Dinero(10000); // 100.00 USD
      final texto = Formato.dolares(dinero);
      expect(texto.replaceAll('\u00A0', ' '), contains('USD 100,00'));
    });

    test('fecha formatea día/mes/año', () {
      final fecha = DateTime(2026, 11, 10, 15, 30);
      expect(Formato.fecha(fecha), equals('10/11/2026'));
    });
  });
}
