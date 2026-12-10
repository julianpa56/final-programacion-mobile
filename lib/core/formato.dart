import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'dinero.dart';

bool _formatoInicializado = false;

/// Inicializa los datos de localización para español de Argentina (es_AR).
Future<void> inicializarFormato() async {
  if (!_formatoInicializado) {
    await initializeDateFormatting('es_AR', null);
    _formatoInicializado = true;
  }
}

/// Utilidades de formateo para la interfaz de usuario en es-AR.
class Formato {
  Formato._();

  static final NumberFormat _formatoDecimal = NumberFormat('#,##0.00', 'es_AR');
  static final DateFormat _formatoFecha = DateFormat('dd/MM/yyyy', 'es_AR');
  static final DateFormat _formatoFechaHora = DateFormat('dd/MM/yyyy HH:mm', 'es_AR');
  static final DateFormat _formatoHora = DateFormat('HH:mm:ss', 'es_AR');

  /// Formatea un importe en centavos como moneda ARS ($ 1.500,50).
  static String pesos(Dinero dinero) {
    return pesosCentavos(dinero.centavos);
  }

  /// Formatea centavos enteros directos en ARS ($ 1.500,50).
  static String pesosCentavos(int centavos) {
    return '\$ ${_formatoDecimal.format(centavos / 100.0)}';
  }

  /// Formatea un importe en centavos como moneda USD (USD 100,00).
  static String dolares(Dinero dinero) {
    return dolaresCentavos(dinero.centavos);
  }

  /// Formatea centavos enteros directos en USD (USD 100,00).
  static String dolaresCentavos(int centavos) {
    return 'USD ${_formatoDecimal.format(centavos / 100.0)}';
  }

  /// Formatea un número simple con separador de miles y coma decimal.
  static String numero(num valor, {int decimales = 2}) {
    if (decimales == 2) {
      return _formatoDecimal.format(valor).trim();
    }
    final formato = NumberFormat.currency(
      locale: 'es_AR',
      symbol: '',
      decimalDigits: decimales,
    );
    return formato.format(valor).trim();
  }

  /// Formatea fecha (ej: 10/11/2026).
  static String fecha(DateTime dt) => _formatoFecha.format(dt.toLocal());

  /// Formatea fecha y hora (ej: 10/11/2026 15:30).
  static String fechaHora(DateTime dt) => _formatoFechaHora.format(dt.toLocal());

  /// Formatea solo la hora (ej: 15:30:00).
  static String hora(DateTime dt) => _formatoHora.format(dt.toLocal());
}
