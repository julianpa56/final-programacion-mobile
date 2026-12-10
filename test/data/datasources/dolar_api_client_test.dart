import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:dolar_app/data/datasources/dolar_api_client.dart';
import 'package:dolar_app/domain/enums.dart';

void main() {
  group('DolarApiClient', () {
    test('parsea respuesta JSON exitosa de DolarApi.com ignorando casas desconocidas', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          '''
          [
            {
              "moneda": "USD",
              "casa": "oficial",
              "nombre": "Oficial",
              "compra": 1020.50,
              "venta": 1060.50,
              "fechaActualizacion": "2026-11-10T15:30:00.000Z"
            },
            {
              "moneda": "USD",
              "casa": "blue",
              "nombre": "Blue",
              "compra": 1200.00,
              "venta": 1220.00,
              "fechaActualizacion": "2026-11-10T15:30:00.000Z"
            },
            {
              "moneda": "EUR",
              "casa": "casa_fantasma_desconocida",
              "nombre": "Desconocida",
              "compra": 500.0,
              "venta": 600.0,
              "fechaActualizacion": null
            }
          ]
          ''',
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = DolarApiClient(client: mockClient);
      final cotizaciones = await apiClient.obtenerCotizaciones();

      expect(cotizaciones.length, equals(2)); // La desconocida fue ignorada
      expect(cotizaciones[0].casa, equals(CasaDolar.oficial));
      expect(cotizaciones[0].compra?.centavos, equals(102050));
      expect(cotizaciones[0].venta?.centavos, equals(106050));
      expect(cotizaciones[0].origen, equals(OrigenDato.api));

      expect(cotizaciones[1].casa, equals(CasaDolar.blue));
      expect(cotizaciones[1].compra?.centavos, equals(120000));
      expect(cotizaciones[1].venta?.centavos, equals(122000));
    });

    test('maneja valores de compra/venta nulos sin arrojar error', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          '''
          [
            {
              "moneda": "USD",
              "casa": "tarjeta",
              "nombre": "Tarjeta",
              "compra": null,
              "venta": 1650.00,
              "fechaActualizacion": null
            }
          ]
          ''',
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = DolarApiClient(client: mockClient);
      final cotizaciones = await apiClient.obtenerCotizaciones();

      expect(cotizaciones.length, equals(1));
      expect(cotizaciones.first.casa, equals(CasaDolar.tarjeta));
      expect(cotizaciones.first.compra, isNull);
      expect(cotizaciones.first.venta?.centavos, equals(165000));
    });

    test('lanza DolarApiException si el código de estado no es 200', () {
      final mockClient = MockClient((request) async {
        return http.Response('Servidor no disponible', 503);
      });

      final apiClient = DolarApiClient(client: mockClient);
      expect(
        () => apiClient.obtenerCotizaciones(),
        throwsA(isA<DolarApiException>()),
      );
    });
  });
}

