import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/ajustes_notifier.dart';

class ConsentimientoScreen extends ConsumerWidget {
  final VoidCallback onContinuar;

  const ConsentimientoScreen({
    super.key,
    required this.onContinuar,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.wifi_lock_outlined,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Permiso de conexión a DolarApi.com',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Para ofrecerte las cotizaciones del dólar en tiempo real, la app necesita conectarse exclusivamente a la API pública DolarApi.com.\n\n'
                'Tus operaciones, saldos y contraseñas NUNCA salen de este dispositivo.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const Spacer(),
              FilledButton.icon(
                icon: const Icon(Icons.check),
                label: const Text('Permitir conexión a DolarApi.com'),
                onPressed: () async {
                  await ref
                      .read(ajustesNotifierProvider.notifier)
                      .setConsentimiento(true);
                  onContinuar();
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.cloud_off_outlined),
                label: const Text('Usar sin conexión (modo offline)'),
                onPressed: () async {
                  await ref
                      .read(ajustesNotifierProvider.notifier)
                      .setConsentimiento(false);
                  onContinuar();
                },
              ),
              const SizedBox(height: 8),
              Text(
                'Podés cambiar este permiso en cualquier momento desde la pantalla de Ajustes.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

