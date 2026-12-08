import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/modelos/token_vencido.dart';
import 'package:app/datos/repositorios/repositorio_sesion.dart';
import 'package:app/datos/servicios/servicio_autenticacion.dart';
import 'package:app/nucleo/almacen_tokens.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _renovacion = '{"data":{"access_token":"acceso-2","refresh_token":"renovacion-2","token_type":"Bearer"}}';

class _AlmacenFalso implements AlmacenTokens {
  String? acceso = 'acceso-1';
  String? renovacion = 'renovacion-1';

  @override
  Future<String?> leerAcceso() async => acceso;

  @override
  Future<String?> leerRenovacion() async => renovacion;

  @override
  Future<void> borrar() async {
    acceso = null;
    renovacion = null;
  }

  @override
  Future<void> guardar({required String acceso, required String renovacion}) async {
    this.acceso = acceso;
    this.renovacion = renovacion;
  }
}

/// Una petición cualquiera que el servidor solo acepta con el token nuevo.
Future<String> _peticion(String token) async {
  if (token != 'acceso-2') throw const TokenVencido();
  return 'respuesta';
}

RepositorioSesion _sesion(_AlmacenFalso almacen, Future<http.Response> Function(http.Request) servidor) =>
    RepositorioSesion(ServicioAutenticacion(ClienteApi(cliente: MockClient(servidor))), almacen);

void main() {
  test('si el token de acceso venció, lo renueva, guarda el par nuevo y repite la petición', () async {
    final almacen = _AlmacenFalso();
    final sesion = _sesion(almacen, (peticion) async {
      expect(peticion.url.path, endsWith('/auth/refresh'));
      expect(peticion.headers['Authorization'], 'Bearer renovacion-1');
      return http.Response(_renovacion, 200);
    });

    expect(await sesion.conAcceso(_peticion), 'respuesta');
    expect(almacen.acceso, 'acceso-2');
    expect(almacen.renovacion, 'renovacion-2');
  });

  test('si el servidor ya no renueva, borra los tokens y avisa que la sesión venció', () async {
    final almacen = _AlmacenFalso();
    final sesion = _sesion(almacen, (_) async => http.Response('{"message":"Unauthenticated."}', 401));

    await expectLater(sesion.conAcceso(_peticion), throwsA(isA<SesionVencida>()));
    expect(almacen.acceso, isNull);
    expect(almacen.renovacion, isNull);
  });

  test('sin tokens guardados avisa que la sesión venció, sin llamar al servidor', () async {
    final almacen = _AlmacenFalso()
      ..acceso = null
      ..renovacion = null;
    final sesion = _sesion(almacen, (_) async => fail('no debía llamar al servidor'));

    await expectLater(sesion.conAcceso(_peticion), throwsA(isA<SesionVencida>()));
  });

  test('dos peticiones que vencen a la vez comparten una sola renovación', () async {
    var renovaciones = 0;
    final sesion = _sesion(_AlmacenFalso(), (_) async {
      renovaciones++;
      return http.Response(_renovacion, 200);
    });

    final respuestas = await Future.wait([sesion.conAcceso(_peticion), sesion.conAcceso(_peticion)]);

    expect(respuestas, ['respuesta', 'respuesta']);
    expect(renovaciones, 1);
  });

  test('si el rechazo llega cuando ya se renovó, usa el token nuevo sin renovar otra vez', () async {
    final almacen = _AlmacenFalso();
    final sesion = _sesion(almacen, (_) async => fail('no debía renovar'));

    final respuesta = await sesion.conAcceso((token) async {
      // Mientras esta petición viajaba, otra ya renovó la sesión.
      if (token == 'acceso-1') await almacen.guardar(acceso: 'acceso-2', renovacion: 'renovacion-2');
      return _peticion(token);
    });

    expect(respuesta, 'respuesta');
  });
}
