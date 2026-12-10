import 'package:flutter/material.dart';
import '../../domain/enums.dart';

/// Banner de advertencia cuando los datos provienen de respaldo offline o no hay red.
class BannerModoOffline extends StatelessWidget {
  final bool desactualizada;
  final OrigenDato origen;

  const BannerModoOffline({
    super.key,
    required this.desactualizada,
    required this.origen,
  });

  @override
  Widget build(BuildContext context) {
    if (origen != OrigenDato.respaldo && !desactualizada) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: colorScheme.errorContainer,
      child: Row(
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 20,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Modo sin conexión: mostrando cotizaciones de respaldo guardadas localmente.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip distintivo que indica la procedencia del dato (API, Caché o Respaldo).
class BadgeOrigenDato extends StatelessWidget {
  final OrigenDato origen;
  final bool desactualizada;

  const BadgeOrigenDato({
    super.key,
    required this.origen,
    this.desactualizada = false,
  });

  @override
  Widget build(BuildContext context) {
    Color colorFondo;
    Color colorTexto;
    IconData icono;

    switch (origen) {
      case OrigenDato.api:
        colorFondo = Colors.green.withValues(alpha: 0.15);
        colorTexto = Colors.green.shade800;
        icono = Icons.fiber_manual_record;
      case OrigenDato.cache:
        colorFondo = Colors.blue.withValues(alpha: 0.15);
        colorTexto = Colors.blue.shade800;
        icono = Icons.access_time;
      case OrigenDato.respaldo:
        colorFondo = Colors.orange.withValues(alpha: 0.2);
        colorTexto = Colors.orange.shade900;
        icono = Icons.cloud_off;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorFondo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 12, color: colorTexto),
          const SizedBox(width: 4),
          Text(
            desactualizada ? 'Respaldo' : origen.etiqueta,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: colorTexto,
            ),
          ),
        ],
      ),
    );
  }
}

