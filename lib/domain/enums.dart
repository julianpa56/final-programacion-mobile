/// Casas del dólar soportadas por DolarApi.com.
///
/// Los identificadores (name) corresponden exactamente a los valores de la API
/// y son los valores persistidos en SQLite. No renombrar.
enum CasaDolar {
  oficial('Oficial'),
  blue('Blue'),
  bolsa('MEP (Bolsa)'),
  contadoconliqui('CCL (Contado con liqui)'),
  mayorista('Mayorista'),
  cripto('Cripto'),
  tarjeta('Tarjeta');

  final String etiqueta;
  const CasaDolar(this.etiqueta);

  /// Devuelve la casa correspondiente o null si es desconocida.
  static CasaDolar? parseOrNull(String valor) {
    final normalizado = valor.trim().toLowerCase();
    for (final casa in CasaDolar.values) {
      if (casa.name.toLowerCase() == normalizado) {
        return casa;
      }
    }
    return null;
  }
}

/// Tipo de operación de compra o venta de dólares.
enum TipoOperacion {
  compra('Compra'),
  venta('Venta');

  final String etiqueta;
  const TipoOperacion(this.etiqueta);

  static TipoOperacion? parseOrNull(String valor) {
    final normalizado = valor.trim().toLowerCase();
    for (final tipo in TipoOperacion.values) {
      if (tipo.name.toLowerCase() == normalizado) {
        return tipo;
      }
    }
    return null;
  }
}

/// Origen de una lectura de cotización para visualización y resiliencia.
enum OrigenDato {
  api('API en vivo'),
  cache('Caché local'),
  respaldo('Respaldo offline');

  final String etiqueta;
  const OrigenDato(this.etiqueta);
}
