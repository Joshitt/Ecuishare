import 'package:app/datos/modelos/evento.dart';
import 'package:app/datos/modelos/perfil.dart';
import 'package:app/datos/modelos/sesion.dart';
import 'package:app/datos/modelos/sesion_vencida.dart';
import 'package:app/datos/repositorios/repositorio_autenticacion.dart';
import 'package:app/datos/repositorios/repositorio_eventos.dart';
import 'package:app/datos/repositorios/repositorio_perfil.dart';
import 'package:app/funcionalidades/perfil/perfil_vm.dart';
import 'package:flutter_test/flutter_test.dart';

class _SinAutenticacion implements RepositorioAutenticacion {
  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<Sesion?> recuperarSesion() => throw UnimplementedError();

  @override
  Future<Sesion> iniciarSesion({required String correo, required String contrasena}) => throw UnimplementedError();
}

class _Perfil implements RepositorioPerfil {
  _Perfil([this.fallo]);

  final Exception? fallo;

  @override
  Future<Perfil> miPerfil() async {
    if (fallo != null) throw fallo!;
    return const Perfil(nombre: 'Lucía', apellidos: 'Ramírez', correo: 'lucia@correo.com');
  }
}

class _Eventos implements RepositorioEventos {
  _Eventos(this.eventos, [this.fallo]);

  final List<Evento> eventos;
  final Exception? fallo;

  @override
  Future<List<Evento>> misEventos() async {
    if (fallo != null) throw fallo!;
    return eventos;
  }
}

Evento _evento(DateTime devolucion, [EstadoEvento estado = EstadoEvento.confirmado]) => Evento(
      id: 1,
      nombre: 'Evento',
      lugar: '',
      inicio: devolucion,
      fin: devolucion,
      devolucion: devolucion,
      estado: estado,
    );

void main() {
  final ahora = DateTime(2026, 12, 7, 12);

  PerfilVm vm({RepositorioPerfil? perfil, RepositorioEventos? eventos, Future<int> Function()? avisos}) => PerfilVm(
        _SinAutenticacion(),
        perfil: perfil ?? _Perfil(),
        eventos: eventos ?? _Eventos([]),
        contarAvisos: avisos,
        reloj: () => ahora,
      );

  test('cuenta como próximos los que no han pasado ni están cerrados, igual que Mis eventos', () async {
    final manana = DateTime(2026, 12, 8);
    final modelo = vm(
      eventos: _Eventos([
        _evento(manana),
        _evento(manana, EstadoEvento.pendiente),
        _evento(manana, EstadoEvento.cancelado),
        _evento(DateTime(2026, 12, 6)),
      ]),
      avisos: () async => 2,
    );

    await modelo.cargar();

    expect(modelo.perfil?.nombreCompleto, 'Lucía Ramírez');
    expect(modelo.eventosProximos, 2);
    expect(modelo.avisosSinLeer, 2);
  });

  test('si un conteo falla o no existe queda sin número y el perfil se ve', () async {
    final modelo = vm(eventos: _Eventos([], Exception('sin red')));

    await modelo.cargar();

    expect(modelo.perfil, isNotNull);
    expect(modelo.eventosProximos, isNull);
    expect(modelo.avisosSinLeer, isNull);
    expect(modelo.fallo, isFalse);
  });

  test('si no se puede cargar el perfil lo indica', () async {
    final modelo = vm(perfil: _Perfil(Exception('sin red')));

    await modelo.cargar();

    expect(modelo.fallo, isTrue);
  });

  test('con la sesión vencida lo indica', () async {
    final modelo = vm(perfil: _Perfil(const SesionVencida()));

    await modelo.cargar();

    expect(modelo.sesionVencida, isTrue);
  });
}
