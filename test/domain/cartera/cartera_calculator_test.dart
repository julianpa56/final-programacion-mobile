import 'package:flutter_test/flutter_test.dart';
import 'package:dolar_app/core/dinero.dart';
import 'package:dolar_app/core/formato.dart';
import 'package:dolar_app/domain/cartera/cartera_calculator.dart';
import 'package:dolar_app/domain/entidades.dart';
import 'package:dolar_app/domain/enums.dart';

void main() {
  setUpAll(() async {
    await inicializarFormato();
  });

  const calc = CarteraCalculator();

  group('CarteraCalculator — Costo Promedio Ponderado y Resumen', () {
    test('compra simple: 100 USD a \$1500', () {
      final operaciones = [
        Operacion(
          id: 1,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(10000), // 100 USD
          precio: const Dinero(150000), // $1500 ARS
          fecha: DateTime(2026, 11, 1, 10, 0),
        ),
      ];

      final resumen = calc.calcularResumen(
        operaciones: operaciones,
        preciosActualesCompra: {CasaDolar.blue: const Dinero(155000)}, // $1550 actual
      );

      expect(resumen.tenencias.length, equals(1));
      final tenencia = resumen.tenencias.first;

      expect(tenencia.casa, equals(CasaDolar.blue));
      expect(tenencia.cantidad.centavos, equals(10000)); // 100 USD
      expect(tenencia.costoTotal.centavos, equals(15000000)); // $150.000 ARS
      expect(tenencia.costoPromedio.centavos, equals(150000)); // $1500 ARS/USD
      expect(tenencia.valorActual?.centavos, equals(15500000)); // 100 * 1550 = $155.000
      expect(tenencia.gananciaNoRealizada?.centavos, equals(500000)); // $5.000 ganancia
      expect(resumen.gananciaRealizada.centavos, equals(0));
    });

    test('dos compras consecutivas ponderan el costo promedio', () {
      // Compra 1: 100 USD a $1500 (costo = $150.000)
      // Compra 2: 50 USD a $1600 (costo = $80.000)
      // Total invertido = $230.000, Tenencia = 150 USD
      // Costo promedio = 230.000 / 150 = $1533.333... -> 153333 centavos
      final operaciones = [
        Operacion(
          id: 1,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(10000), // 100 USD
          precio: const Dinero(150000), // $1500
          fecha: DateTime(2026, 11, 1, 10, 0),
        ),
        Operacion(
          id: 2,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(5000), // 50 USD
          precio: const Dinero(160000), // $1600
          fecha: DateTime(2026, 11, 2, 10, 0),
        ),
      ];

      final resumen = calc.calcularResumen(
        operaciones: operaciones,
        preciosActualesCompra: {CasaDolar.blue: const Dinero(160000)},
      );

      final tenencia = resumen.tenencias.first;
      expect(tenencia.cantidad.centavos, equals(15000)); // 150 USD
      expect(tenencia.costoTotal.centavos, equals(23000000)); // $230.000
      expect(tenencia.costoPromedio.centavos, equals(153333)); // $1533,33
    });

    test('venta parcial calcula resultado realizado y reduce costo proporcionalmente', () {
      // 150 USD acumulados con costo $230.000 (promedio $1533.33)
      // Venta de 50 USD a $1700 (ingreso = 50 * 1700 = $85.000 = 8500000 centavos)
      // Costo proporcional vendido = (230.000 * 50 / 150) = $76.666.67 = 7666667 centavos
      // Resultado venta = 8500000 - 7666667 = 833333 centavos ($8333.33)
      // Tenencia remanente: 100 USD, Costo remanente: $153.333.33 = 15333333 centavos
      final operaciones = [
        Operacion(
          id: 1,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(10000),
          precio: const Dinero(150000),
          fecha: DateTime(2026, 11, 1),
        ),
        Operacion(
          id: 2,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(5000),
          precio: const Dinero(160000),
          fecha: DateTime(2026, 11, 2),
        ),
        Operacion(
          id: 3,
          usuarioId: 1,
          tipo: TipoOperacion.venta,
          casa: CasaDolar.blue,
          cantidad: const Dinero(5000),
          precio: const Dinero(170000),
          fecha: DateTime(2026, 11, 3),
        ),
      ];

      final resumen = calc.calcularResumen(
        operaciones: operaciones,
        preciosActualesCompra: {CasaDolar.blue: const Dinero(170000)},
      );

      expect(resumen.gananciaRealizada.centavos, equals(833333)); // $8.333,33

      final tenencia = resumen.tenencias.first;
      expect(tenencia.cantidad.centavos, equals(10000)); // Quedan 100 USD
      expect(tenencia.costoTotal.centavos, equals(15333333)); // $153.333,33
      expect(tenencia.costoPromedio.centavos, equals(153333)); // Promedio intacto
    });

    test('venta total consume exactamente todo el costo remanente a cero', () {
      final operaciones = [
        Operacion(
          id: 1,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(10000),
          precio: const Dinero(150000),
          fecha: DateTime(2026, 11, 1),
        ),
        Operacion(
          id: 2,
          usuarioId: 1,
          tipo: TipoOperacion.venta,
          casa: CasaDolar.blue,
          cantidad: const Dinero(10000),
          precio: const Dinero(180000), // Venta a $1800
          fecha: DateTime(2026, 11, 2),
        ),
      ];

      final resumen = calc.calcularResumen(
        operaciones: operaciones,
        preciosActualesCompra: {CasaDolar.blue: const Dinero(180000)},
      );

      // Tenencias activas solo muestra las que tienen cantidad > 0
      expect(resumen.tenencias, isEmpty);
      expect(resumen.totalInvertido.centavos, equals(0));
      expect(resumen.totalActual.centavos, equals(0));
      // Ganancia de $30.000 ($180.000 - $150.000)
      expect(resumen.gananciaRealizada.centavos, equals(3000000));
    });

    test('validarVenta rechaza venta si supera el stock disponible', () {
      final operaciones = [
        Operacion(
          id: 1,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(15000), // 150 USD
          precio: const Dinero(150000),
          fecha: DateTime(2026, 11, 1),
        ),
      ];

      expect(
        () => calc.validarVenta(
          operaciones: operaciones,
          casa: CasaDolar.blue,
          cantidadVenta: const Dinero(20000), // 200 USD
        ),
        throwsA(
          isA<StockInsuficienteException>().having(
            (e) => e.toString(),
            'mensaje',
            contains('Stock disponible: USD 150,00 Blue'),
          ),
        ),
      );
    });

    test('operaciones de distintas casas son totalmente independientes', () {
      final operaciones = [
        Operacion(
          id: 1,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(10000),
          precio: const Dinero(150000),
          fecha: DateTime(2026, 11, 1),
        ),
        Operacion(
          id: 2,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.oficial,
          cantidad: const Dinero(20000),
          precio: const Dinero(100000),
          fecha: DateTime(2026, 11, 1),
        ),
      ];

      final resumen = calc.calcularResumen(
        operaciones: operaciones,
        preciosActualesCompra: {
          CasaDolar.blue: const Dinero(160000),
          CasaDolar.oficial: const Dinero(105000),
        },
      );

      expect(resumen.tenencias.length, equals(2));
      final blue = resumen.tenencias.firstWhere((t) => t.casa == CasaDolar.blue);
      final oficial = resumen.tenencias.firstWhere((t) => t.casa == CasaDolar.oficial);

      expect(blue.cantidad.centavos, equals(10000));
      expect(oficial.cantidad.centavos, equals(20000));
    });

    test('precio actual nulo excluye esa casa de totalActual y la lista en casasExcluidas', () {
      final operaciones = [
        Operacion(
          id: 1,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.tarjeta,
          cantidad: const Dinero(5000),
          precio: const Dinero(160000),
          fecha: DateTime(2026, 11, 1),
        ),
      ];

      final resumen = calc.calcularResumen(
        operaciones: operaciones,
        preciosActualesCompra: {CasaDolar.tarjeta: null}, // Sin cotización
      );

      expect(resumen.tenencias.length, equals(1));
      expect(resumen.casasExcluidasPorFaltaDePrecio, contains(CasaDolar.tarjeta));
      expect(resumen.totalActual.centavos, equals(0));
    });

    test('validarConsistenciaTrasBorrado detecta ventas posteriores sin stock', () {
      // 1. Compra 100 USD (id: 1)
      // 2. Compra 50 USD (id: 2)
      // 3. Venta 120 USD (id: 3)
      // Si se borra la compra de 100 USD (id: 1), la venta de 120 USD (id: 3) queda solo con 50 USD de stock -> inconsistente
      final operaciones = [
        Operacion(
          id: 1,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(10000), // 100 USD
          precio: const Dinero(150000),
          fecha: DateTime(2026, 11, 1),
        ),
        Operacion(
          id: 2,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(5000), // 50 USD
          precio: const Dinero(150000),
          fecha: DateTime(2026, 11, 2),
        ),
        Operacion(
          id: 3,
          usuarioId: 1,
          tipo: TipoOperacion.venta,
          casa: CasaDolar.blue,
          cantidad: const Dinero(12000), // 120 USD
          precio: const Dinero(160000),
          fecha: DateTime(2026, 11, 3),
        ),
      ];

      final inconsistencias = calc.validarConsistenciaTrasBorrado(
        operacionesActuales: operaciones,
        operacionIdABorrar: 1,
      );

      expect(inconsistencias.length, equals(1));
      expect(inconsistencias.first.operacionId, equals(3));
      expect(inconsistencias.first.cantidadVenta.centavos, equals(12000));
      expect(inconsistencias.first.stockDisponibleEnEseMomento.centavos, equals(5000));
    });

    test('estadísticas para gráficos agrupan compras/ventas y resultado acumulado', () {
      final fecha1 = DateTime(2026, 11, 1, 10, 0);
      final fecha2 = DateTime(2026, 11, 2, 11, 0);

      final operaciones = [
        Operacion(
          id: 1,
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(10000),
          precio: const Dinero(150000),
          fecha: fecha1,
        ),
        Operacion(
          id: 2,
          usuarioId: 1,
          tipo: TipoOperacion.venta,
          casa: CasaDolar.blue,
          cantidad: const Dinero(5000),
          precio: const Dinero(170000),
          fecha: fecha2,
        ),
      ];

      final stats = calc.calcularEstadisticas(operaciones);

      expect(stats.operacionesPorDia.length, equals(2));
      expect(stats.resultadoAcumulado.length, equals(1));
      expect(stats.resultadoAcumulado.first.resultadoAcumulado.centavos, equals(1000000)); // $10.000 ganancia
      expect(stats.distribucionInversion.length, equals(1));
      expect(stats.distribucionInversion.first.casa, equals(CasaDolar.blue));
    });
  });
}

