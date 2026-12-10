import 'package:meta/meta.dart';
import '../../core/dinero.dart';
import '../enums.dart';
import 'tenencia.dart';

/// Resumen global consolidado de la cartera del usuario.
@immutable
class ResumenCartera {
  final Dinero totalInvertido;
  final Dinero totalActual;
  final Dinero gananciaNoRealizada;
  final Dinero gananciaRealizada;
  final List<TenenciaPorTipo> tenencias;
  final List<CasaDolar> casasExcluidasPorFaltaDePrecio;

  const ResumenCartera({
    required this.totalInvertido,
    required this.totalActual,
    required this.gananciaNoRealizada,
    required this.gananciaRealizada,
    required this.tenencias,
    this.casasExcluidasPorFaltaDePrecio = const [],
  });

  const ResumenCartera.vacia()
      : totalInvertido = const Dinero.cero(),
        totalActual = const Dinero.cero(),
        gananciaNoRealizada = const Dinero.cero(),
        gananciaRealizada = const Dinero.cero(),
        tenencias = const [],
        casasExcluidasPorFaltaDePrecio = const [];

  /// Ganancia total (realizada + no realizada).
  Dinero get gananciaTotal => gananciaRealizada + gananciaNoRealizada;

  /// Porcentaje de rendimiento no realizado sobre lo invertido.
  double? get porcentajeRendimientoNoRealizado {
    if (totalInvertido.centavos <= 0) return null;
    return (gananciaNoRealizada.centavos / totalInvertido.centavos) * 100.0;
  }
}

