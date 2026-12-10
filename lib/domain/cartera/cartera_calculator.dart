import '../../core/dinero.dart';
import '../../core/formato.dart';
import '../entidades.dart';
import '../enums.dart';
import 'estadisticas_cartera.dart';
import 'resumen_cartera.dart';
import 'tenencia.dart';

class StockInsuficienteException implements Exception {
  final CasaDolar casa;
  final Dinero stockDisponible;
  final Dinero cantidadSolicitada;

  const StockInsuficienteException({
    required this.casa,
    required this.stockDisponible,
    required this.cantidadSolicitada,
  });

  @override
  String toString() {
    return 'Stock insuficiente para vender ${Formato.dolares(cantidadSolicitada)} ${casa.etiqueta}. '
        'Stock disponible: ${Formato.dolares(stockDisponible)} ${casa.etiqueta}.';
  }
}

class InconsistenciaOperacion {
  final int operacionId;
  final DateTime fecha;
  final CasaDolar casa;
  final Dinero cantidadVenta;
  final Dinero stockDisponibleEnEseMomento;

  const InconsistenciaOperacion({
    required this.operacionId,
    required this.fecha,
    required this.casa,
    required this.cantidadVenta,
    required this.stockDisponibleEnEseMomento,
  });

  @override
  String toString() {
    return 'La venta de ${Formato.dolares(cantidadVenta)} ${casa.etiqueta} del ${Formato.fecha(fecha)} '
        'quedaría sin stock suficiente (stock disponible: ${Formato.dolares(stockDisponibleEnEseMomento)}).';
  }
}

class ResultadoCalculoVenta {
  final Dinero ingreso;
  final Dinero costoVendido;
  final Dinero resultadoRealizado;

  const ResultadoCalculoVenta({
    required this.ingreso,
    required this.costoVendido,
    required this.resultadoRealizado,
  });
}

/// Motor de cálculo puro para la cartera de inversiones en dólares.
///
/// Implementa método de Costo Promedio Ponderado y reglas de la cátedra.
class CarteraCalculator {
  const CarteraCalculator();

  /// Ordena las operaciones cronológicamente por fecha y luego por id (estable).
  List<Operacion> ordenarOperaciones(List<Operacion> operaciones) {
    final copia = List<Operacion>.from(operaciones);
    copia.sort((a, b) {
      final cmp = a.fecha.compareTo(b.fecha);
      if (cmp != 0) return cmp;
      final idA = a.id ?? 0;
      final idB = b.id ?? 0;
      return idA.compareTo(idB);
    });
    return copia;
  }

  /// Calcula la tenencia de dólares disponible para una casa en un momento dado.
  Dinero calcularStockDisponible({
    required List<Operacion> operaciones,
    required CasaDolar casa,
    DateTime? hastaFecha,
  }) {
    final ordenadas = ordenarOperaciones(operaciones);
    var stockCentavos = 0;

    for (final op in ordenadas) {
      if (op.casa != casa) continue;
      if (hastaFecha != null && op.fecha.isAfter(hastaFecha)) break;

      if (op.tipo == TipoOperacion.compra) {
        stockCentavos += op.cantidad.centavos;
      } else {
        stockCentavos -= op.cantidad.centavos;
      }
    }

    if (stockCentavos < 0) stockCentavos = 0;
    return Dinero(stockCentavos);
  }

  /// Valida si se puede ejecutar una venta. Si la cantidad solicitada supera
  /// el stock disponible hasta esa fecha, lanza [StockInsuficienteException].
  void validarVenta({
    required List<Operacion> operaciones,
    required CasaDolar casa,
    required Dinero cantidadVenta,
    DateTime? fechaVenta,
  }) {
    final disponible = calcularStockDisponible(
      operaciones: operaciones,
      casa: casa,
      hastaFecha: fechaVenta,
    );

    if (cantidadVenta > disponible) {
      throw StockInsuficienteException(
        casa: casa,
        stockDisponible: disponible,
        cantidadSolicitada: cantidadVenta,
      );
    }
  }

  /// Calcula las posiciones/tenencias activas y la ganancia realizada total.
  ResumenCartera calcularResumen({
    required List<Operacion> operaciones,
    required Map<CasaDolar, Dinero?> preciosActualesCompra,
  }) {
    final ordenadas = ordenarOperaciones(operaciones);

    // Estado acumulado por casa: cantidad y costo total
    final cantidades = <CasaDolar, int>{};
    final costos = <CasaDolar, int>{};
    var gananciaRealizadaCentavos = 0;

    for (final op in ordenadas) {
      final casa = op.casa;
      final cantActual = cantidades[casa] ?? 0;
      final costoActual = costos[casa] ?? 0;

      if (op.tipo == TipoOperacion.compra) {
        final costoCompra = op.costoTotal.centavos;
        cantidades[casa] = cantActual + op.cantidad.centavos;
        costos[casa] = costoActual + costoCompra;
      } else {
        // Venta
        final qVenta = op.cantidad.centavos;
        final pVenta = op.precio.centavos;
        final ingresoVenta = costoEnCentavos(qVenta, pVenta);

        int costoDeLoVendido;
        if (cantActual <= 0) {
          costoDeLoVendido = 0;
        } else if (qVenta >= cantActual) {
          // Venta total: se consume todo el costo para evitar residuos
          costoDeLoVendido = costoActual;
        } else {
          // Venta parcial: proporción exacta de costo con redondeo half-up
          costoDeLoVendido = ((costoActual * qVenta) + (cantActual ~/ 2)) ~/ cantActual;
        }

        final resultadoVenta = ingresoVenta - costoDeLoVendido;
        gananciaRealizadaCentavos += resultadoVenta;

        final nuevoStock = cantActual - qVenta;
        final nuevoCosto = nuevoStock <= 0 ? 0 : costoActual - costoDeLoVendido;

        cantidades[casa] = nuevoStock > 0 ? nuevoStock : 0;
        costos[casa] = nuevoCosto > 0 ? nuevoCosto : 0;
      }
    }

    final tenencias = <TenenciaPorTipo>[];
    final casasExcluidas = <CasaDolar>[];
    var totalInvertidoCentavos = 0;
    var totalActualCentavos = 0;
    var totalInvertidoConPrecio = 0;

    for (final casa in CasaDolar.values) {
      final cant = cantidades[casa] ?? 0;
      final costo = costos[casa] ?? 0;

      if (cant > 0) {
        final precioActual = preciosActualesCompra[casa];
        final tenencia = TenenciaPorTipo(
          casa: casa,
          cantidad: Dinero(cant),
          costoTotal: Dinero(costo),
          precioActual: precioActual,
        );

        tenencias.add(tenencia);
        totalInvertidoCentavos += costo;

        if (precioActual != null) {
          totalActualCentavos += tenencia.valorActual!.centavos;
          totalInvertidoConPrecio += costo;
        } else {
          casasExcluidas.add(casa);
        }
      }
    }

    final totalInvertido = Dinero(totalInvertidoCentavos);
    final totalActual = Dinero(totalActualCentavos);
    // Ganancia no realizada calculada sobre las casas que tienen precio de mercado
    final gananciaNoRealizada = Dinero(totalActualCentavos - totalInvertidoConPrecio);
    final gananciaRealizada = Dinero(gananciaRealizadaCentavos);

    return ResumenCartera(
      totalInvertido: totalInvertido,
      totalActual: totalActual,
      gananciaNoRealizada: gananciaNoRealizada,
      gananciaRealizada: gananciaRealizada,
      tenencias: tenencias,
      casasExcluidasPorFaltaDePrecio: casasExcluidas,
    );
  }

  /// Calcula las estadísticas para los 4 gráficos de la aplicación.
  EstadisticasCartera calcularEstadisticas(List<Operacion> operaciones) {
    if (operaciones.isEmpty) {
      return const EstadisticasCartera.vacia();
    }

    final ordenadas = ordenarOperaciones(operaciones);

    // 1. Compras y ventas por día
    final mapaDias = <DateTime, _MontoDia>{};

    // 2. Resultado acumulado por venta
    final puntosResultado = <PuntoResultadoAcumulado>[];
    final cantidades = <CasaDolar, int>{};
    final costos = <CasaDolar, int>{};
    var acumuladoCentavos = 0;

    for (final op in ordenadas) {
      // Agrupación por día (sin hora)
      final dia = DateTime(op.fecha.year, op.fecha.month, op.fecha.day);
      final montoPesos = op.costoTotal.centavos;

      final actualDia = mapaDias.putIfAbsent(dia, () => _MontoDia());
      if (op.tipo == TipoOperacion.compra) {
        actualDia.comprasCentavos += montoPesos;
      } else {
        actualDia.ventasCentavos += montoPesos;
      }

      // Seguimiento de resultado acumulado
      final casa = op.casa;
      final cantActual = cantidades[casa] ?? 0;
      final costoActual = costos[casa] ?? 0;

      if (op.tipo == TipoOperacion.compra) {
        cantidades[casa] = cantActual + op.cantidad.centavos;
        costos[casa] = costoActual + montoPesos;
      } else {
        final qVenta = op.cantidad.centavos;
        final ingresoVenta = montoPesos;

        int costoDeLoVendido;
        if (cantActual <= 0) {
          costoDeLoVendido = 0;
        } else if (qVenta >= cantActual) {
          costoDeLoVendido = costoActual;
        } else {
          costoDeLoVendido = ((costoActual * qVenta) + (cantActual ~/ 2)) ~/ cantActual;
        }

        final resultadoVenta = ingresoVenta - costoDeLoVendido;
        acumuladoCentavos += resultadoVenta;

        puntosResultado.add(
          PuntoResultadoAcumulado(
            fecha: op.fecha,
            resultadoOperacion: Dinero(resultadoVenta),
            resultadoAcumulado: Dinero(acumuladoCentavos),
          ),
        );

        final nuevoStock = cantActual - qVenta;
        cantidades[casa] = nuevoStock > 0 ? nuevoStock : 0;
        costos[casa] = nuevoStock <= 0 ? 0 : costoActual - costoDeLoVendido;
      }
    }

    final opsPorDia = mapaDias.entries.map((e) {
      return OperacionesPorDia(
        fecha: e.key,
        totalComprasPesos: Dinero(e.value.comprasCentavos),
        totalVentasPesos: Dinero(e.value.ventasCentavos),
      );
    }).toList()
      ..sort((a, b) => a.fecha.compareTo(b.fecha));

    // 3. Distribución de lo invertido actual por tipo
    var totalInvertido = 0;
    for (final c in costos.values) {
      if (c > 0) totalInvertido += c;
    }

    final distribucion = <DistribucionInversion>[];
    for (final entry in costos.entries) {
      final cVal = entry.value;
      final cant = cantidades[entry.key] ?? 0;
      if (cVal > 0 && cant > 0) {
        final pct = totalInvertido > 0 ? (cVal / totalInvertido) * 100.0 : 0.0;
        distribucion.add(
          DistribucionInversion(
            casa: entry.key,
            montoInvertido: Dinero(cVal),
            porcentaje: pct,
          ),
        );
      }
    }

    return EstadisticasCartera(
      operacionesPorDia: opsPorDia,
      resultadoAcumulado: puntosResultado,
      distribucionInversion: distribucion,
    );
  }

  /// Verifica si eliminar la operación con id [operacionIdABorrar] dejaría
  /// alguna venta posterior con stock insuficiente (historial inconsistente).
  List<InconsistenciaOperacion> validarConsistenciaTrasBorrado({
    required List<Operacion> operacionesActuales,
    required int operacionIdABorrar,
  }) {
    final inconsistencias = <InconsistenciaOperacion>[];
    final filtradas = operacionesActuales.where((o) => o.id != operacionIdABorrar).toList();
    final ordenadas = ordenarOperaciones(filtradas);

    final stocks = <CasaDolar, int>{};

    for (final op in ordenadas) {
      final casa = op.casa;
      final stockActual = stocks[casa] ?? 0;

      if (op.tipo == TipoOperacion.compra) {
        stocks[casa] = stockActual + op.cantidad.centavos;
      } else {
        if (op.cantidad.centavos > stockActual) {
          inconsistencias.add(
            InconsistenciaOperacion(
              operacionId: op.id ?? 0,
              fecha: op.fecha,
              casa: casa,
              cantidadVenta: op.cantidad,
              stockDisponibleEnEseMomento: Dinero(stockActual),
            ),
          );
        }
        final nuevoStock = stockActual - op.cantidad.centavos;
        stocks[casa] = nuevoStock > 0 ? nuevoStock : 0;
      }
    }

    return inconsistencias;
  }
}

class _MontoDia {
  int comprasCentavos = 0;
  int ventasCentavos = 0;
}

