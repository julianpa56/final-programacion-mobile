import 'package:meta/meta.dart';
import '../../core/dinero.dart';
import '../enums.dart';

@immutable
class OperacionesPorDia {
  final DateTime fecha;
  final Dinero totalComprasPesos;
  final Dinero totalVentasPesos;

  const OperacionesPorDia({
    required this.fecha,
    required this.totalComprasPesos,
    required this.totalVentasPesos,
  });
}

@immutable
class PuntoResultadoAcumulado {
  final DateTime fecha;
  final Dinero resultadoOperacion;
  final Dinero resultadoAcumulado;

  const PuntoResultadoAcumulado({
    required this.fecha,
    required this.resultadoOperacion,
    required this.resultadoAcumulado,
  });
}

@immutable
class DistribucionInversion {
  final CasaDolar casa;
  final Dinero montoInvertido;
  final double porcentaje;

  const DistribucionInversion({
    required this.casa,
    required this.montoInvertido,
    required this.porcentaje,
  });
}

@immutable
class EstadisticasCartera {
  final List<OperacionesPorDia> operacionesPorDia;
  final List<PuntoResultadoAcumulado> resultadoAcumulado;
  final List<DistribucionInversion> distribucionInversion;

  const EstadisticasCartera({
    required this.operacionesPorDia,
    required this.resultadoAcumulado,
    required this.distribucionInversion,
  });

  const EstadisticasCartera.vacia()
      : operacionesPorDia = const [],
        resultadoAcumulado = const [],
        distribucionInversion = const [];
}

