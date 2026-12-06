import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../datos/repositorios/repositorio_autenticacion.dart';
import '../datos/repositorios/repositorio_conexion.dart';
import '../datos/servicios/servicio_autenticacion.dart';
import '../datos/servicios/servicio_conexion.dart';
import '../funcionalidades/autenticacion/inicio_sesion_vm.dart';
import '../funcionalidades/autenticacion/vistas/pagina_inicio_sesion.dart';
import '../funcionalidades/diagnostico/diagnostico_vm.dart';
import '../funcionalidades/diagnostico/vistas/pagina_vitrina.dart';
import '../funcionalidades/mis_eventos/vistas/pagina_mis_eventos.dart';
import 'almacen_tokens_cifrado.dart';
import 'red/cliente_api.dart';

/// Nombres de las rutas. Navega con `context.go(Rutas.x)`, nunca con texto suelto.
abstract final class Rutas {
  static const inicio = '/';
  static const misEventos = '/mis-eventos';

  /// Pantalla de desarrollo (prueba de conexión y estilos).
  static const vitrina = '/vitrina';
}

/// Mapa de navegación de la app (go_router).
GoRouter crearEnrutador() => GoRouter(
      initialLocation: Rutas.inicio,
      routes: [
        GoRoute(
          path: Rutas.inicio,
          builder: (context, state) => ChangeNotifierProvider(
            create: (_) => InicioSesionVm(
              RepositorioAutenticacionApi(ServicioAutenticacion(ClienteApi()), const AlmacenTokensCifrado()),
            ),
            child: const PaginaInicioSesion(),
          ),
        ),
        GoRoute(
          path: Rutas.misEventos,
          // Sin nombre (p. ej. al recargar en desarrollo) vuelve al inicio de sesión;
          // la sesión persistente es la historia #2.
          redirect: (context, state) => state.extra is String ? null : Rutas.inicio,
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
