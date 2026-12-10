import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/ajustes_notifier.dart';
import '../../application/auth_notifier.dart';
import '../../application/cotizaciones_notifier.dart';

class AjustesScreen extends ConsumerWidget {
  const AjustesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ajustesAsync = ref.watch(ajustesNotifierProvider);
    final sesion = ref.watch(sesionNotifierProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes y configuración'),
      ),
      body: ajustesAsync.when(
        data: (ajustes) {
          final consentimiento = ajustes.consentimientoInternet ?? false;
          final intervalo = ajustes.intervaloHistoricoMinutos;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              // Sección Usuario
              Card(
                elevation: 0.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(Icons.person, size: 32, color: Theme.of(context).colorScheme.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sesion?.nombre ?? 'Usuario',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              sesion?.email ?? '',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.outline,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Text(
                'CONEXIÓN Y RESILIENCIA',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),

              Card(
                elevation: 0.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Conexión a DolarApi.com'),
                      subtitle: Text(
                        consentimiento
                            ? 'Permitida: la app consulta cotizaciones oficiales en vivo.'
                            : 'Denegada: la app opera en modo offline utilizando solo respaldos locales.',
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: consentimiento,
                      onChanged: (nuevoValor) async {
                        await ref
                            .read(ajustesNotifierProvider.notifier)
                            .setConsentimiento(nuevoValor);
                        await ref
                            .read(cotizacionesNotifierProvider.notifier)
                            .refrescar();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Frecuencia de captura histórica'),
                      subtitle: Text(
                        'Guarda una foto en SQLite cada $intervalo minuto${intervalo > 1 ? "s" : ""}.',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: DropdownButton<int>(
                        value: intervalo,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('1 min')),
                          DropdownMenuItem(value: 5, child: Text('5 min')),
                          DropdownMenuItem(value: 15, child: Text('15 min')),
                          DropdownMenuItem(value: 30, child: Text('30 min')),
                          DropdownMenuItem(value: 60, child: Text('60 min')),
                        ],
                        onChanged: (min) {
                          if (min != null) {
                            ref
                                .read(ajustesNotifierProvider.notifier)
                                .setIntervaloHistorico(min);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Text(
                'HERRAMIENTAS DE DESARROLLO (DEMO)',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),

              Card(
                elevation: 0.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.science_outlined),
                      title: const Text('Cargar 48 h de datos simulados'),
                      subtitle: const Text(
                        'Genera puntos horarios de cotizaciones para ver los gráficos de inmediato.',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: FilledButton.tonal(
                        child: const Text('Cargar'),
                        onPressed: () async {
                          await ref
                              .read(ajustesNotifierProvider.notifier)
                              .cargarDatosDemo();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Datos simulados de 48h cargados.')),
                            );
                          }
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.delete_sweep_outlined),
                      title: const Text('Limpiar datos simulados'),
                      subtitle: const Text(
                        'Elimina todas las cotizaciones de histórico marcadas como prueba.',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: OutlinedButton(
                        child: const Text('Limpiar'),
                        onPressed: () async {
                          await ref
                              .read(ajustesNotifierProvider.notifier)
                              .eliminarDatosDemo();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Datos simulados eliminados.')),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
                onPressed: () async {
                  await ref.read(sesionNotifierProvider.notifier).cerrarSesion();
                },
              ),
              const SizedBox(height: 24),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

