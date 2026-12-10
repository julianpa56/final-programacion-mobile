import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/ajustes_notifier.dart';
import '../../application/providers.dart';
import '../../core/formato.dart';
import '../../data/repositories/cotizaciones_repository.dart';
import '../../domain/enums.dart';
import '../widgets/estado_vacio.dart';

class HistoricoScreen extends ConsumerStatefulWidget {
  const HistoricoScreen({super.key});

  @override
  ConsumerState<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends ConsumerState<HistoricoScreen> {
  CasaDolar _casaSeleccionada = CasaDolar.blue;
  Duration _rangoSeleccionado = const Duration(hours: 24);
  String _etiquetaRango = '24 h';

  final List<MapEntry<String, Duration>> _rangos = const [
    MapEntry('6 h', Duration(hours: 6)),
    MapEntry('24 h', Duration(hours: 24)),
    MapEntry('48 h', Duration(hours: 48)),
    MapEntry('7 días', Duration(days: 7)),
  ];

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(cotizacionesRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de cotizaciones'),
      ),
      body: Column(
        children: [
          // 1. Selector horizontal de casa
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: CasaDolar.values.map((casa) {
                final esSeleccionada = casa == _casaSeleccionada;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(casa.etiqueta),
                    selected: esSeleccionada,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _casaSeleccionada = casa;
                        });
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // 2. Selector de rango temporal
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _rangos.map((entry) {
                final esActivo = entry.key == _etiquetaRango;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(entry.key),
                    selected: esActivo,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _etiquetaRango = entry.key;
                          _rangoSeleccionado = entry.value;
                        });
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          // 3. Gráfico o Estado Vacío
          Expanded(
            child: FutureBuilder<List<HistoricoPunto>>(
              future: repo.obtenerHistorico(
                casa: _casaSeleccionada,
                rango: _rangoSeleccionado,
                incluirDemo: true,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final puntos = snapshot.data ?? [];
                if (puntos.length < 2) {
                  return EstadoVacio(
                    icono: Icons.auto_graph_outlined,
                    titulo: 'Sin datos suficientes para graficar',
                    descripcion:
                        'Aún no se han capturado suficientes cotizaciones de ${_casaSeleccionada.etiqueta} en el rango seleccionado ($_etiquetaRango).\n'
                        'Podés cargar 48 horas de datos simulados para visualizar las series.',
                    accion: FilledButton.icon(
                      icon: const Icon(Icons.science_outlined),
                      label: const Text('Cargar datos de prueba (48 h)'),
                      onPressed: () async {
                        await ref
                            .read(ajustesNotifierProvider.notifier)
                            .cargarDatosDemo();
                        setState(() {});
                      },
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 24, 24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _IndicadorLeyenda(
                            color: Theme.of(context).colorScheme.primary,
                            texto: 'Venta',
                          ),
                          const SizedBox(width: 24),
                          const _IndicadorLeyenda(
                            color: Colors.green,
                            texto: 'Compra',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: _GraficoLineasHistorico(puntos: puntos),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _IndicadorLeyenda extends StatelessWidget {
  final Color color;
  final String texto;

  const _IndicadorLeyenda({required this.color, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}

class _GraficoLineasHistorico extends StatelessWidget {
  final List<HistoricoPunto> puntos;

  const _GraficoLineasHistorico({required this.puntos});

  @override
  Widget build(BuildContext context) {
    final spotsVenta = <FlSpot>[];
    final spotsCompra = <FlSpot>[];

    final t0 = puntos.first.fecha.millisecondsSinceEpoch.toDouble();

    for (final p in puntos) {
      final x = (p.fecha.millisecondsSinceEpoch - t0) / 1000.0 / 3600.0; // horas relativas
      if (p.venta != null) {
        spotsVenta.add(FlSpot(x, p.venta!.aMonto));
      }
      if (p.compra != null) {
        spotsCompra.add(FlSpot(x, p.compra!.aMonto));
      }
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (val, meta) {
                final horas = val.toInt();
                return Text('${horas}h', style: const TextStyle(fontSize: 10));
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 60,
              getTitlesWidget: (val, meta) {
                return Text('\$ ${val.toInt()}', style: const TextStyle(fontSize: 10));
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          if (spotsVenta.isNotEmpty)
            LineChartBarData(
              spots: spotsVenta,
              isCurved: true,
              color: Theme.of(context).colorScheme.primary,
              barWidth: 3,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              ),
            ),
          if (spotsCompra.isNotEmpty)
            LineChartBarData(
              spots: spotsCompra,
              isCurved: true,
              color: Colors.green,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
            ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final esVenta = spot.barIndex == 0;
                return LineTooltipItem(
                  '${esVenta ? "Venta" : "Compra"}: \$ ${Formato.numero(spot.y)}',
                  TextStyle(
                    color: esVenta ? Theme.of(context).colorScheme.primary : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}

