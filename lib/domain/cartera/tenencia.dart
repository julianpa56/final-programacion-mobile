import 'package:meta/meta.dart';
import '../../core/dinero.dart';
import '../enums.dart';

/// Representa la posición o tenencia activa de un tipo específico de dólar.
@immutable
class TenenciaPorTipo {
  final CasaDolar casa;
  final Dinero cantidad; // en centavos de USD
  final Dinero costoTotal; // en centavos de ARS invertidos
  final Dinero? precioActual; // en centavos de ARS por USD (precio de compra de la casa)

  const TenenciaPorTipo({
    required this.casa,
    required this.cantidad,
    required this.costoTotal,
    this.precioActual,
  });

  /// Costo promedio ponderado en centavos de ARS por cada USD.
  /// (costoTotal / cantidad)
  Dinero get costoPromedio {
    if (cantidad.esCero) return const Dinero.cero();
    // costoTotal está en centavos de ARS, cantidad en centavos de USD.
    // Para obtener precio en centavos de ARS por USD:
    // (costoTotal * 100 + cantidad / 2) ~/ cantidad (con half-up)
    final centavosPromedio =
        ((costoTotal.centavos * 100) + (cantidad.centavos ~/ 2)) ~/
            cantidad.centavos;
    return Dinero(centavosPromedio);
  }

  /// Valorización actual de la tenencia según el precio de mercado ("compra" de la casa).
  Dinero? get valorActual {
    if (precioActual == null) return null;
    return Dinero(costoEnCentavos(cantidad.centavos, precioActual!.centavos));
  }

  /// Ganancia o pérdida no realizada: valorActual - costoTotal.
  Dinero? get gananciaNoRealizada {
    final vActual = valorActual;
    if (vActual == null) return null;
    return vActual - costoTotal;
  }

  /// Rendimiento porcentual no realizado.
  double? get porcentajeGananciaNoRealizada {
    if (costoTotal.centavos <= 0) return null;
    final ganancia = gananciaNoRealizada;
    if (ganancia == null) return null;
    return (ganancia.centavos / costoTotal.centavos) * 100.0;
  }
}

