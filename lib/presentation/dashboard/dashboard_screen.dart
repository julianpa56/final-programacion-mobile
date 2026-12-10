import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/auth_notifier.dart';
import '../../application/cartera_notifier.dart';
import '../../application/cotizaciones_notifier.dart';
import '../../core/dinero.dart';
import '../../core/formato.dart';
import '../../domain/cartera/estadisticas_cartera.dart';
import '../../domain/cartera/resumen_cartera.dart';
import '../../domain/entidades.dart';
import '../../domain/enums.dart';
import '../ajustes/ajustes_screen.dart';
import '../widgets/indicador_conexion.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionNotifierProvider).value;
    final resumen = ref.watch(carteraNotifierProvider);
    final estadisticas = ref.watch(estadisticasNotifierProvider);
    final cotizaciones = ref.watch(cotizacionesNotifierProvider).value ?? [];

    final tieneRespaldo = cotizaciones.any((c) => c.desactualizada);
    final primerOrigen = cotizaciones.isNotEmpty ? cotizaciones.first.origen : OrigenDato.respaldo;

    return Scaffold(
      appBar: AppBar(
        title: Text('Hola, ${sesion?.nombre.split(" ").first ?? "Inversor"}'),
        actions: [
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const AjustesScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref
            .read(cotizacionesNotifierProvider.notifier)
            .refrescar(forzar: true),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            if (tieneRespaldo)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BannerModoOffline(
                  desactualizada: tieneRespaldo,
                  origen: primerOrigen,
                ),
              ),

            // Header con badge de origen
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'RESUMEN GENERAL',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                BadgeOrigenDato(
                  origen: primerOrigen,
                  desactualizada: tieneRespaldo,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Tarjetas KPI
            _GridKpis(resumen: resumen),
            const SizedBox(height: 20),

            // Cotizaciones rápidas
            _SeccionCotizacionesRapidas(cotizaciones: cotizaciones),
            const SizedBox(height: 20),

            // Gráfico 1: Distribución de cartera
            _CardGraficoDistribucion(distribucion: estadisticas.distribucionInversion),
            const SizedBox(height: 16),

            // Gráfico 2: Compras vs Ventas
            _CardGraficoComprasVentas(operacionesPorDia: estadisticas.operacionesPorDia),
            const SizedBox(height: 16),

            // Gráfico 3: Resultado acumulado de ventas
            _CardGraficoResultadoAcumulado(resultadoAcumulado: estadisticas.resultadoAcumulado),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _GridKpis extends StatelessWidget {
  final ResumenCartera resumen;

  const _GridKpis({required this.resumen});

  @override
  Widget build(BuildContext context) {
    final ganNoRealizada = resumen.gananciaNoRealizada;
    final esPosNoRealizada = ganNoRealizada.centavos >= 0;
    final colorNoRealizada = esPosNoRealizada ? Colors.green.shade700 : Colors.red.shade700;

    final ganRealizada = resumen.gananciaRealizada;
    final esPosRealizada = ganRealizada.centavos >= 0;
    final colorRealizada = esPosRealizada ? Colors.green.shade700 : Colors.red.shade700;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                titulo: 'Total Invertido',
                valor: Formato.pesos(resumen.totalInvertido),
                icono: Icons.account_balance_wallet_outlined,
                colorIcono: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiCard(
                titulo: 'Valor de Mercado',
                valor: Formato.pesos(resumen.totalActual),
                icono: Icons.insights_outlined,
                colorIcono: Colors.deepPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                titulo: 'Ganancia No Realizada',
                valor: '${esPosNoRealizada ? "+" : ""}${Formato.pesos(ganNoRealizada)}',
                subtitulo: resumen.porcentajeRendimientoNoRealizado != null
                    ? '${Formato.numero(resumen.porcentajeRendimientoNoRealizado!)}%'
                    : null,
                icono: esPosNoRealizada ? Icons.trending_up : Icons.trending_down,
                colorIcono: colorNoRealizada,
                colorTexto: colorNoRealizada,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiCard(
                titulo: 'Ganancia Realizada',
                valor: '${esPosRealizada ? "+" : ""}${Formato.pesos(ganRealizada)}',
                icono: Icons.savings_outlined,
                colorIcono: colorRealizada,
                colorTexto: colorRealizada,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final String? subtitulo;
  final IconData icono;
  final Color colorIcono;
  final Color? colorTexto;

  const _KpiCard({
    required this.titulo,
    required this.valor,
    this.subtitulo,
    required this.icono,
    required this.colorIcono,
    this.colorTexto,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0.8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, size: 20, color: colorIcono),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              valor,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colorTexto,
              ),
            ),
            if (subtitulo != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitulo!,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: colorTexto,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SeccionCotizacionesRapidas extends StatelessWidget {
  final List<Cotizacion> cotizaciones;

  const _SeccionCotizacionesRapidas({required this.cotizaciones});

  @override
  Widget build(BuildContext context) {
    if (cotizaciones.isEmpty) return const SizedBox.shrink();

    Cotizacion? blue;
    Cotizacion? oficial;

    for (final c in cotizaciones) {
      if (c.casa == CasaDolar.blue) blue = c;
      if (c.casa == CasaDolar.oficial) oficial = c;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'COTIZACIONES DE REFERENCIA',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            if (blue != null)
              Expanded(
                child: _CardMiniCotizacion(
                  nombre: 'Dólar Blue',
                  compra: blue.compra,
                  venta: blue.venta,
                  color: Colors.blue.shade700,
                ),
              ),
            const SizedBox(width: 12),
            if (oficial != null)
              Expanded(
                child: _CardMiniCotizacion(
                  nombre: 'Dólar Oficial',
                  compra: oficial.compra,
                  venta: oficial.venta,
                  color: Colors.teal.shade700,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _CardMiniCotizacion extends StatelessWidget {
  final String nombre;
  final Dinero? compra;
  final Dinero? venta;
  final Color color;

  const _CardMiniCotizacion({
    required this.nombre,
    required this.compra,
    required this.venta,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(nombre, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('C: ${compra != null ? Formato.pesos(compra!) : "-"}', style: const TextStyle(fontSize: 11)),
                Text('V: ${venta != null ? Formato.pesos(venta!) : "-"}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardGraficoDistribucion extends StatelessWidget {
  final List<DistribucionInversion> distribucion;

  const _CardGraficoDistribucion({required this.distribucion});

  @override
  Widget build(BuildContext context) {
    if (distribucion.isEmpty) {
      return const _CardGraficoVacio(
        titulo: 'Distribución de Inversión',
        mensaje: 'Sin posiciones activas en cartera.',
      );
    }

    final colores = [
      Colors.blue,
      Colors.teal,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.green,
      Colors.indigo,
    ];

    final secciones = <PieChartSectionData>[];
    for (var i = 0; i < distribucion.length; i++) {
      final item = distribucion[i];
      final color = colores[i % colores.length];
      secciones.add(
        PieChartSectionData(
          value: item.porcentaje,
          title: '${Formato.numero(item.porcentaje, decimales: 1)}%',
          color: color,
          radius: 50,
          titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      );
    }

    return Card(
      elevation: 0.8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Distribución de Inversión', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: PieChart(
                PieChartData(sections: secciones, centerSpaceRadius: 28, sectionsSpace: 2),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: List.generate(distribucion.length, (i) {
                final item = distribucion[i];
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: colores[i % colores.length], shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    Text(item.casa.etiqueta, style: const TextStyle(fontSize: 11)),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardGraficoComprasVentas extends StatelessWidget {
  final List<OperacionesPorDia> operacionesPorDia;

  const _CardGraficoComprasVentas({required this.operacionesPorDia});

  @override
  Widget build(BuildContext context) {
    if (operacionesPorDia.isEmpty) {
      return const _CardGraficoVacio(
        titulo: 'Compras vs Ventas por Día',
        mensaje: 'Aún no registraste compras ni ventas.',
      );
    }

    final barGroups = <BarChartGroupData>[];
    final ultimosDias = operacionesPorDia.length > 7
        ? operacionesPorDia.sublist(operacionesPorDia.length - 7)
        : operacionesPorDia;

    for (var i = 0; i < ultimosDias.length; i++) {
      final dia = ultimosDias[i];
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(toY: dia.totalComprasPesos.aMonto, color: Colors.green, width: 8),
            BarChartRodData(toY: dia.totalVentasPesos.aMonto, color: Colors.orange, width: 8),
          ],
        ),
      );
    }

    return Card(
      elevation: 0.8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Compras vs Ventas por Día (ARS)', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Container(width: 8, height: 8, color: Colors.green),
                    const SizedBox(width: 4),
                    const Text('Compras', style: TextStyle(fontSize: 10)),
                    const SizedBox(width: 8),
                    Container(width: 8, height: 8, color: Colors.orange),
                    const SizedBox(width: 4),
                    const Text('Ventas', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: BarChart(
                BarChartData(
                  barGroups: barGroups,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, _) {
                          final idx = val.toInt();
                          if (idx >= 0 && idx < ultimosDias.length) {
                            return Text(
                              '${ultimosDias[idx].fecha.day}/${ultimosDias[idx].fecha.month}',
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardGraficoResultadoAcumulado extends StatelessWidget {
  final List<PuntoResultadoAcumulado> resultadoAcumulado;

  const _CardGraficoResultadoAcumulado({required this.resultadoAcumulado});

  @override
  Widget build(BuildContext context) {
    if (resultadoAcumulado.isEmpty) {
      return const _CardGraficoVacio(
        titulo: 'Resultado Acumulado de Ventas',
        mensaje: 'Aún no registraste ninguna venta para graficar ganancias.',
      );
    }

    final spots = <FlSpot>[];
    for (var i = 0; i < resultadoAcumulado.length; i++) {
      spots.add(FlSpot(i.toDouble(), resultadoAcumulado[i].resultadoAcumulado.aMonto));
    }

    return Card(
      elevation: 0.8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resultado Acumulado Realizado (ARS)', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  titlesData: const FlTitlesData(
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Colors.green.shade700,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.green.withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardGraficoVacio extends StatelessWidget {
  final String titulo;
  final String mensaje;

  const _CardGraficoVacio({required this.titulo, required this.mensaje});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Center(
              child: Text(
                mensaje,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.outline, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
