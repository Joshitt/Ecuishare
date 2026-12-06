import 'dart:convert';

import 'package:app/nucleo/config/configuracion.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('post envía el cuerpo como JSON a la ruta de la API', () async {
    late http.Request enviada;
    final api = ClienteApi(cliente: MockClient((peticion) async {
      enviada = peticion;
      return http.Response('{}', 200);
    }));

    await api.post('/auth/login', cuerpo: {'email': 'a@b.test', 'password': 'x'});

    expect(enviada.method, 'POST');
    expect(enviada.url.toString(), '${Configuracion.urlServidor}${Configuracion.rutaApi}/auth/login');
    expect(enviada.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(enviada.body), {'email': 'a@b.test', 'password': 'x'});
  });

  // La renovación de sesión manda el token de refresco como Bearer y nada más (RF-09).
  test('post con token envía Authorization Bearer y no lleva cuerpo', () async {
    late http.Request enviada;
    final api = ClienteApi(cliente: MockClient((peticion) async {
      enviada = peticion;
      return http.Response('{}', 200);
    }));

    await api.post('/auth/refresh', token: '36|renovacion');

    expect(enviada.method, 'POST');
    expect(enviada.headers['Authorization'], 'Bearer 36|renovacion');
    expect(enviada.body, isEmpty);
  });

  test('get con token envía el encabezado Authorization Bearer', () async {
    late http.Request enviada;
    final api = ClienteApi(cliente: MockClient((peticion) async {
      enviada = peticion;
      return http.Response('{}', 200);
    }));

    await api.get('/auth/perfil', token: '35|acceso');

    expect(enviada.headers['Authorization'], 'Bearer 35|acceso');
  });
}
