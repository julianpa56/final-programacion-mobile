import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/reloj.dart';
import '../../domain/entidades.dart';
import '../../domain/enums.dart';
import 'dolar_api_dto.dart';

class DolarApiException implements Exception {
  final String mensaje;
  const DolarApiException(this.mensaje);

  @override
  String toString() => mensaje;
}

class DolarApiClient {
  static const String urlDolares = 'https://dolarapi.com/v1/dolares';
  static const Duration timeoutDuration = Duration(seconds: 5);

  final http.Client client;
  final Reloj reloj;

  DolarApiClient({
    http.Client? client,
    this.reloj = relojSistema,
  }) : client = client ?? http.Client();

  /// Consulta la API de cotizaciones con timeout de 5 segundos.
  /// Lanza [DolarApiException] si la conexión falla o el código HTTP no es 200.
  Future<List<Cotizacion>> obtenerCotizaciones() async {
    try {
      final respuesta = await client
          .get(Uri.parse(urlDolares))
          .timeout(timeoutDuration);

      if (respuesta.statusCode != 200) {
        throw DolarApiException(
          'Error al consultar DolarApi.com: código ${respuesta.statusCode}',
        );
      }

      final dynamic cuerpo = jsonDecode(respuesta.body);
      if (cuerpo is! List) {
        throw const DolarApiException('La respuesta de la API no es una lista.');
      }

      final ahora = reloj();
      final cotizaciones = <Cotizacion>[];

      for (final item in cuerpo) {
        if (item is Map<String, dynamic>) {
          final dto = DolarApiDto.fromJson(item);
          final entidad = dto.aEntidad(
            origen: OrigenDato.api,
            capturadoEn: ahora,
          );
          if (entidad != null) {
            cotizaciones.add(entidad);
          }
        }
      }

      return cotizaciones;
    } on TimeoutException {
      throw const DolarApiException(
        'Tiempo de espera agotado al conectar con DolarApi.com (5s).',
      );
    } on DolarApiException {
      rethrow;
    } catch (e) {
      throw DolarApiException('Error de red al consultar cotizaciones: $e');
    }
  }
}

