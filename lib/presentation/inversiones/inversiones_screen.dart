import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/cartera_notifier.dart';
import '../../core/formato.dart';
import '../../domain/cartera/tenencia.dart';
import '../operaciones/nueva_operacion_screen.dart';
import '../widgets/estado_vacio.dart';

class InversionesScreen extends ConsumerWidget {
  const InversionesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumen = ref.watch(carteraNotifierProvider);
    final tenencias = resumen.tenencias;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tenencias e inversiones'),
      ),
      body: tenencias.isEmpty
          ? EstadoVacio(
              icono: Icons.pie_chart_outline,
              titulo: 'No tenés dólares en cartera',
              descripcion:
                  'Tus posiciones activas aparecerán acá cuando registres una compra de dólares.',
              accion: FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Comprar dólares'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const NuevaOperacionScreen(),
                    ),
                  );
                },
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: tenencias.length,
              itemBuilder: (context, index) {
                final tenencia = tenencias[index];
                return _TarjetaTenencia(tenencia: tenencia);
              },
            ),
    );
  }
}

class _TarjetaTenencia extends StatelessWidget {
  final TenenciaPorTipo tenencia;

  const _TarjetaTenencia({required this.tenencia});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ganancia = tenencia.gananciaNoRealizada;
    final pct = tenencia.porcentajeGananciaNoRealizada;
    final esPositiva = ganancia != null && ganancia.centavos >= 0;
    final colorGanancia = esPositiva ? Colors.green.shade700 : Colors.red.shade700;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        tenencia.casa.etiqueta.substring(0, 1),
                        style: TextStyle(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tenencia.casa.etiqueta,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Costo promedio: ${Formato.pesos(tenencia.costoPromedio)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  Formato.dolares(tenencia.cantidad),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Invertido', style: theme.textTheme.bodySmall),
                    Text(
                      Formato.pesos(tenencia.costoTotal),
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Valor Actual de Mercado', style: theme.textTheme.bodySmall),
                    Text(
                      tenencia.valorActual != null ? Formato.pesos(tenencia.valorActual!) : 'Sin cotización',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ],
                ),
              ],
            ),
            if (ganancia != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colorGanancia.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          esPositiva ? Icons.trending_up : Icons.trending_down,
                          size: 18,
                          color: colorGanancia,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Ganancia no realizada:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: colorGanancia,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${esPositiva ? "+" : ""}${Formato.pesos(ganancia)} (${pct != null ? Formato.numero(pct) : 0}%)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: colorGanancia,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

