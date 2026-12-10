import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/cotizaciones_notifier.dart';
import '../../core/formato.dart';
import '../../domain/entidades.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/indicador_conexion.dart';

class CotizacionesScreen extends ConsumerStatefulWidget {
  const CotizacionesScreen({super.key});

  @override
  ConsumerState<CotizacionesScreen> createState() => _CotizacionesScreenState();
}

class _CotizacionesScreenState extends ConsumerState<CotizacionesScreen>
    with WidgetsBindingObserver {
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _iniciarPolling();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _detenerPolling();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _iniciarPolling();
      // Refresco inmediato al volver a primer plano
      ref.read(cotizacionesNotifierProvider.notifier).refrescar();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _detenerPolling();
    }
  }

  void _iniciarPolling() {
    _detenerPolling();
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      ref.read(cotizacionesNotifierProvider.notifier).refrescar();
    });
  }

  void _detenerPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    final cotizacionesAsync = ref.watch(cotizacionesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cotizaciones en vivo'),
        actions: [
          IconButton(
            tooltip: 'Actualizar ahora',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(cotizacionesNotifierProvider.notifier).refrescar(forzar: true);
            },
          ),
        ],
      ),
      body: cotizacionesAsync.when(
        data: (cotizaciones) {
          if (cotizaciones.isEmpty) {
            return EstadoVacio(
              icono: Icons.cloud_off_outlined,
              titulo: 'No hay cotizaciones disponibles',
              descripcion:
                  'No se pudo conectar a DolarApi.com ni se encontraron respaldos previos.',
              accion: FilledButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
                onPressed: () => ref
                    .read(cotizacionesNotifierProvider.notifier)
                    .refrescar(forzar: true),
              ),
            );
          }

          final tieneDesactualizada = cotizaciones.any((c) => c.desactualizada);
          final primerOrigen = cotizaciones.first.origen;

          return Column(
            children: [
              if (tieneDesactualizada)
                BannerModoOffline(
                  desactualizada: true,
                  origen: primerOrigen,
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref
                      .read(cotizacionesNotifierProvider.notifier)
                      .refrescar(forzar: true),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: cotizaciones.length,
                    itemBuilder: (context, index) {
                      final cot = cotizaciones[index];
                      return _TarjetaCotizacion(cotizacion: cot);
                    },
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => EstadoVacio(
          icono: Icons.error_outline,
          titulo: 'Error al cargar cotizaciones',
          descripcion: err.toString(),
          accion: FilledButton(
            child: const Text('Reintentar'),
            onPressed: () => ref
                .read(cotizacionesNotifierProvider.notifier)
                .refrescar(forzar: true),
          ),
        ),
      ),
    );
  }
}

class _TarjetaCotizacion extends StatelessWidget {
  final Cotizacion cotizacion;

  const _TarjetaCotizacion({required this.cotizacion});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spread = cotizacion.spread;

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
                Text(
                  cotizacion.nombre,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                BadgeOrigenDato(
                  origen: cotizacion.origen,
                  desactualizada: cotizacion.desactualizada,
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Compra (te pagan)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cotizacion.compra != null
                            ? Formato.pesos(cotizacion.compra!)
                            : 'No disponible',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: cotizacion.compra != null ? null : theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: theme.colorScheme.outlineVariant,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Venta (te cobran)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cotizacion.venta != null
                            ? Formato.pesos(cotizacion.venta!)
                            : 'No disponible',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (spread != null || cotizacion.fechaActualizacion != null) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (spread != null)
                    Text(
                      'Spread: ${Formato.pesos(spread)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  if (cotizacion.fechaActualizacion != null)
                    Text(
                      'Act: ${Formato.hora(cotizacion.fechaActualizacion!)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

