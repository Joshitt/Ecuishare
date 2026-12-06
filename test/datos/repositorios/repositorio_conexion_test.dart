import 'package:app/datos/repositorios/repositorio_conexion.dart';
import 'package:app/datos/servicios/servicio_conexion.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

RepositorioConexionApi _con(MockClient cliente) =>
    RepositorioConexionApi(ServicioConexion(ClienteApi(cliente: cliente)));

void main() {
  test('401 sin token cuenta como conectado (respuesta real del contrato)', () async {
    final repo = _con(MockClient((_) async => http.Response(
          '{"error":{"codigo":"NO_AUTENTICADO","mensaje":"Inicia sesión para continuar","detalles":{}}}',
          401,
        )));
    final estado = await repo.comprobar();
    expect(estado.conectado, isTrue);
    expect(estado.detalle, 'HTTP 401');
  });

  test('un 500 no cuenta como conectado', () async {
    final estado = await _con(MockClient((_) async => http.Response('', 500))).comprobar();
    expect(estado.conectado, isFalse);
  });

  test('sin red devuelve no conectado y no lanza', () async {
    final estado = await _con(MockClient((_) async => throw http.ClientException('sin red'))).comprobar();
    expect(estado.conectado, isFalse);
  });

  test('la petición va a <servidor>/api/v1/articulos', () async {
    late Uri pedida;
    await _con(MockClient((r) async {
      pedida = r.url;
      return http.Response('', 401);
    })).comprobar();
    expect(pedida.path, '/api/v1/articulos');
  });
}
