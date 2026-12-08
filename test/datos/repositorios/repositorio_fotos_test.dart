import 'dart:convert';

import 'package:app/datos/modelos/espacio.dart';
import 'package:app/datos/modelos/recurso.dart';
import 'package:app/datos/repositorios/repositorio_fotos.dart';
import 'package:app/datos/repositorios/repositorio_sesion.dart';
import 'package:app/datos/servicios/servicio_autenticacion.dart';
import 'package:app/datos/servicios/servicio_fotos.dart';
import 'package:app/nucleo/almacen_tokens.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _AlmacenFalso implements AlmacenTokens {
  String acceso = 'acceso-1';

  @override
  Future<String?> leerAcceso() async => acceso;

  @override
  Future<String?> leerRenovacion() async => 'renovacion-1';

  @override
  Future<void> borrar() async {}

  @override
  Future<void> guardar({required String acceso, required String renovacion}) async => this.acceso = acceso;
}

RepositorioFotosApi _repositorio(Future<http.Response> Function(http.Request) servidor) {
  final api = ClienteApi(cliente: MockClient(servidor));
  return RepositorioFotosApi(ServicioFotos(api), RepositorioSesion(ServicioAutenticacion(api), _AlmacenFalso()));
}

void main() {
  test('el catálogo entrega la dirección de la foto, o nada si el artículo no tiene', () {
    final fila = {'id': 5, 'nombre': 'Cámara', 'categoria_id': 2, 'libres': 1, 'areas': <Object>[]};
    const url = '/api/v1/articulos/5/foto';

    expect(Recurso.fromJson({...fila, 'foto_url': url}).fotoUrl, url);
    expect(Recurso.fromJson({...fila, 'foto_url': url}).sinLibres().fotoUrl, url);
    expect(Recurso.fromJson(fila).fotoUrl, isNull);
    expect(Espacio.fromJson({...fila, 'foto_url': url}).fotoUrl, url);
    expect(Espacio.fromJson({...fila, 'foto_url': null}).fotoUrl, isNull);
  });

  test('descarga la foto con el token, sin repetir /api/v1, y la guarda en memoria', () async {
    final pedidas = <http.Request>[];
    final repositorio = _repositorio((peticion) async {
      pedidas.add(peticion);
      return http.Response.bytes([1, 2, 3], 200, headers: {'content-type': 'image/jpeg'});
    });

    expect(await repositorio.foto('/api/v1/articulos/5/foto'), [1, 2, 3]);
    expect(await repositorio.foto('/api/v1/articulos/5/foto'), [1, 2, 3]);

    expect(pedidas.single.url.path, '/api/v1/articulos/5/foto');
    expect(pedidas.single.headers['Authorization'], 'Bearer acceso-1');
  });

  test('si el token venció, lo renueva y vuelve a pedir la foto', () async {
    final repositorio = _repositorio((peticion) async {
      if (peticion.url.path.endsWith('/foto')) {
        return peticion.headers['Authorization'] == 'Bearer acceso-2'
            ? http.Response.bytes([7], 200)
            : http.Response('{}', 401);
      }
      return http.Response(
          jsonEncode({
            'data': {'access_token': 'acceso-2', 'refresh_token': 'renovacion-2'},
          }),
          200);
    });

    expect(await repositorio.foto('/api/v1/articulos/5/foto'), [7]);
  });

  test('sin foto o sin red no falla, y se vuelve a intentar la siguiente vez', () async {
    var intentos = 0;
    final repositorio = _repositorio((peticion) async {
      intentos++;
      if (intentos == 1) throw http.ClientException('sin red');
      return http.Response('{}', 404);
    });

    expect(await repositorio.foto('/api/v1/articulos/5/foto'), isNull);
    expect(await repositorio.foto('/api/v1/articulos/5/foto'), isNull);
    expect(intentos, 2);
  });

  test('no manda el token a una dirección que no sea de la API', () async {
    final repositorio = _repositorio((peticion) async => fail('no debía pedirse ${peticion.url}'));

    expect(await repositorio.foto('https://otro.sitio/foto.jpg'), isNull);
  });
}
