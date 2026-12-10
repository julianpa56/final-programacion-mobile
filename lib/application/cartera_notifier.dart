import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/dinero.dart';
import '../domain/cartera/cartera_calculator.dart';
import '../domain/cartera/estadisticas_cartera.dart';
import '../domain/cartera/resumen_cartera.dart';
import '../domain/enums.dart';
import 'cotizaciones_notifier.dart';
import 'operaciones_notifier.dart';

const _calculator = CarteraCalculator();

/// Provider derivado que recalcula la cartera reactivamente cuando cambian
/// las operaciones del usuario o las cotizaciones de mercado.
final carteraNotifierProvider = Provider<ResumenCartera>((ref) {
  final operacionesAsync = ref.watch(operacionesNotifierProvider);
  final cotizacionesAsync = ref.watch(cotizacionesNotifierProvider);

  final operaciones = operacionesAsync.value ?? const [];
  final cotizaciones = cotizacionesAsync.value ?? const [];

  final mapaPrecios = <CasaDolar, Dinero?>{
    for (final cot in cotizaciones) cot.casa: cot.compra,
  };

  return _calculator.calcularResumen(
    operaciones: operaciones,
    preciosActualesCompra: mapaPrecios,
  );
});

/// Provider derivado para las estadísticas de los gráficos.
final estadisticasNotifierProvider = Provider<EstadisticasCartera>((ref) {
  final operacionesAsync = ref.watch(operacionesNotifierProvider);
  final operaciones = operacionesAsync.value ?? const [];

  return _calculator.calcularEstadisticas(operaciones);
});

