import '../../core/dinero.dart';
import '../../domain/entidades.dart';
import '../../domain/enums.dart';

/// DTO para deserializar el JSON devuelto por DolarApi.com (`/v1/dolares`).
class DolarApiDto {
  final String moneda;
  final String casa;
  final String nombre;
  final double? compra;
  final double? venta;
  final String? fechaActualizacion;

  const DolarApiDto({
    required this.moneda,
    required this.casa,
    required this.nombre,
    this.compra,
    this.venta,
    this.fechaActualizacion,
  });

  factory DolarApiDto.fromJson(Map<String, dynamic> json) {
    return DolarApiDto(
      moneda: json['moneda'] as String? ?? 'USD',
      casa: json['casa'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      compra: (json['compra'] as num?)?.toDouble(),
      venta: (json['venta'] as num?)?.toDouble(),
      fechaActualizacion: json['fechaActualizacion'] as String?,
    );
  }

  /// Convierte el DTO a la entidad de dominio [Cotizacion].
  /// Devuelve null si la casa no es reconocida por el enum oficial [CasaDolar].
  Cotizacion? aEntidad({
    required OrigenDato origen,
    required DateTime capturadoEn,
  }) {
    final casaEnum = CasaDolar.parseOrNull(casa);
    if (casaEnum == null) {
      return null; // Se ignoran casas no soportadas
    }

    DateTime? fechaAct;
    if (fechaActualizacion != null) {
      fechaAct = DateTime.tryParse(fechaActualizacion!);
    }

    final compraDinero = compra != null ? Dinero.desdeMonto(compra!) : null;
    final ventaDinero = venta != null ? Dinero.desdeMonto(venta!) : null;

    return Cotizacion(
      casa: casaEnum,
      nombre: casaEnum.etiqueta,
      compra: compraDinero,
      venta: ventaDinero,
      fechaActualizacion: fechaAct,
      origen: origen,
      desactualizada: origen == OrigenDato.respaldo,
      capturadoEn: capturadoEn,
    );
  }
}

