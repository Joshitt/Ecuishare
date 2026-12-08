import 'dart:convert';

import 'package:app/datos/modelos/funcion_no_disponible.dart';
import 'package:app/datos/modelos/perfil.dart';
import 'package:app/datos/repositorios/repositorio_perfil.dart';
import 'package:app/datos/repositorios/repositorio_sesion.dart';
import 'package:app/datos/servicios/servicio_autenticacion.dart';
import 'package:app/datos/servicios/servicio_perfil.dart';
import 'package:app/nucleo/almacen_tokens.dart';
import 'package:app/nucleo/red/cliente_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _AlmacenFalso implements AlmacenTokens {
  @override
  Future<String?> leerAcceso() async => 'acceso-1';

  @override
  Future<String?> leerRenovacion() async => 'renovacion-1';

  @override
  Future<void> borrar() async {}

  @override
  Future<void> guardar({required String acceso, required String renovacion}) async {}
}

RepositorioPerfilApi _repositorio(Future<http.Response> Function(http.Request) servidor) {
  final api = ClienteApi(cliente: MockClient(servidor));
  return RepositorioPerfilApi(ServicioPerfil(api), RepositorioSesion(ServicioAutenticacion(api), _AlmacenFalso()));
}

void main() {
  test('convierte la respuesta de GET /auth/perfil, pedida con el token de acceso', () async {
    late http.Request pedida;
    final repositorio = _repositorio((peticion) async {
      pedida = peticion;
      return http.Response(
        jsonEncode({
          'usuario': {'nombre': 'Lucía', 'apellidos': 'Ramírez Soto', 'email': 'lucia@correo.com'},
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final perfil = await repositorio.miPerfil();

    expect(pedida.url.path, endsWith('/auth/perfil'));
    expect(pedida.headers['Authorization'], 'Bearer acceso-1');
    expect(perfil.nombreCompleto, 'Lucía Ramírez Soto');
    expect(perfil.correo, 'lucia@correo.com');
  });

  test('las iniciales salen del nombre y del primer apellido', () {
    expect(const Perfil(nombre: 'lucía', apellidos: 'ramírez soto', correo: '').iniciales, 'LR');
    expect(const Perfil(nombre: 'Ana', apellidos: '', correo: '').iniciales, 'A');
  });

  test('si el servidor no tiene el perfil, avisa que la función no está disponible', () {
    final repositorio = _repositorio((_) async => http.Response('', 404));

    expect(repositorio.miPerfil(), throwsA(isA<FuncionNoDisponible>()));
  });
}
