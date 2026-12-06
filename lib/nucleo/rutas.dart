import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../datos/repositorios/repositorio_autenticacion.dart';
import '../datos/repositorios/repositorio_conexion.dart';
import '../datos/servicios/servicio_autenticacion.dart';
import '../datos/servicios/servicio_conexion.dart';
import '../funcionalidades/autenticacion/arranque_vm.dart';
import '../funcionalidades/autenticacion/inicio_sesion_vm.dart';
import '../funcionalidades/autenticacion/vistas/pagina_arranque.dart';
import '../funcionalidades/autenticacion/vistas/pagina_inicio_sesion.dart';
import '../funcionalidades/diagnostico/diagnostico_vm.dart';
import '../funcionalidades/diagnostico/vistas/pagina_vitrina.dart';
import '../funcionalidades/mis_eventos/vistas/pagina_mis_eventos.dart';
import 'almacen_tokens_cifrado.dart';
import 'red/cliente_api.dart';

/// Nombres de las rutas. Navega con `context.go(Rutas.x)`, nunca con texto suelto.
abstract final class Rutas {
  static const inicio = '/';

  /// Primera pantalla: decide si hay sesión guardada (RF-09).
  static const arranque = '/arranque';

  static const misEventos = '/mis-eventos';

  /// Pantalla de desarrollo (prueba de conexión y estilos).
  static const vitrina = '/vitrina';
}

RepositorioAutenticacion _repositorioAutenticacion() =>
    RepositorioAutenticacionApi(ServicioAutenticacion(ClienteApi()), const AlmacenTokensCifrado());

/// Mapa de navegación de la app (go_router).
GoRouter crearEnrutador() => GoRouter(
      initialLocation: Rutas.arranque,
      routes: [
        GoRoute(
          path: Rutas.arranque,
          builder: (context, state) => ChangeNotifierProvider(
            create: (_) => ArranqueVm(_repositorioAutenticacion()),
            child: const PaginaArranque(),
          ),
        ),
        GoRoute(
          path: Rutas.inicio,
          builder: (context, state) => ChangeNotifierProvider(
            create: (_) => InicioSesionVm(_repositorioAutenticacion()),
            child: const PaginaInicioSesion(),
          ),
        ),
        GoRoute(
          path: Rutas.misEventos,
          // Sin nombre (p. ej. al recargar en desarrollo) vuelve al arranque,
          // que lo recupera de la sesión guardada.
          redirect: (context, state) => state.extra is String ? null : Rutas.arranque,
          builder: (context, state) => PaginaMisEventos(nombre: state.extra! as String),
        ),
        GoRoute(
          path: Rutas.vitrina,
          builder: (context, state) => ChangeNotifierProvider(
            create: (_) => DiagnosticoVm(RepositorioConexionApi(ServicioConexion(ClienteApi()))),
            child: const PaginaVitrina(),
          ),
        ),
      ],
    );
