import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../compartido/contador_avisos_vm.dart';
import '../compartido/widgets/marco_navegacion.dart';
import '../datos/repositorios/repositorio_autenticacion.dart';
import '../datos/repositorios/repositorio_avisos.dart';
import '../datos/repositorios/repositorio_catalogo.dart';
import '../datos/repositorios/repositorio_conexion.dart';
import '../datos/repositorios/repositorio_eventos.dart';
import '../datos/repositorios/repositorio_fotos.dart';
import '../datos/repositorios/repositorio_perfil.dart';
import '../datos/repositorios/repositorio_qr.dart';
import '../datos/repositorios/repositorio_recuperacion.dart';
import '../datos/repositorios/repositorio_registro.dart';
import '../datos/repositorios/repositorio_sesion.dart';
import '../datos/servicios/servicio_autenticacion.dart';
import '../datos/servicios/servicio_avisos.dart';
import '../datos/servicios/servicio_catalogo.dart';
import '../datos/servicios/servicio_conexion.dart';
import '../datos/servicios/servicio_eventos.dart';
import '../datos/servicios/servicio_fotos.dart';
import '../datos/servicios/servicio_perfil.dart';
import '../datos/servicios/servicio_qr.dart';
import '../datos/servicios/servicio_recuperacion.dart';
import '../datos/servicios/servicio_registro.dart';
import '../funcionalidades/autenticacion/arranque_vm.dart';
import '../funcionalidades/autenticacion/crear_cuenta_vm.dart';
import '../funcionalidades/autenticacion/inicio_sesion_vm.dart';
import '../funcionalidades/autenticacion/restablecer_contrasena_vm.dart';
import '../funcionalidades/autenticacion/vistas/pagina_arranque.dart';
import '../funcionalidades/autenticacion/vistas/pagina_crear_cuenta.dart';
import '../funcionalidades/autenticacion/vistas/pagina_inicio_sesion.dart';
import '../funcionalidades/autenticacion/vistas/pagina_restablecer_contrasena.dart';
import '../funcionalidades/avisos/avisos_vm.dart';
import '../funcionalidades/avisos/vistas/pagina_notificaciones.dart';
import '../funcionalidades/diagnostico/diagnostico_vm.dart';
import '../funcionalidades/diagnostico/vistas/pagina_vitrina.dart';
import '../funcionalidades/mis_eventos/detalle_evento_vm.dart';
import '../funcionalidades/mis_eventos/mis_eventos_vm.dart';
import '../funcionalidades/mis_eventos/vistas/pagina_detalle_evento.dart';
import '../funcionalidades/mis_eventos/vistas/pagina_mis_eventos.dart';
import '../funcionalidades/nuevo_evento/nuevo_evento_vm.dart';
import '../funcionalidades/nuevo_evento/solicitud_vm.dart';
import '../funcionalidades/nuevo_evento/vistas/elegir_fecha_hora.dart';
import '../funcionalidades/nuevo_evento/vistas/pagina_catalogo.dart';
import '../funcionalidades/nuevo_evento/vistas/pagina_nuevo_evento.dart';
import '../funcionalidades/nuevo_evento/vistas/pagina_resumen.dart';
import '../funcionalidades/perfil/ayuda_vm.dart';
import '../funcionalidades/perfil/informacion_personal_vm.dart';
import '../funcionalidades/perfil/perfil_vm.dart';
import '../funcionalidades/perfil/seguridad_vm.dart';
import '../funcionalidades/perfil/vistas/pagina_ayuda.dart';
import '../funcionalidades/perfil/vistas/pagina_informacion_personal.dart';
import '../funcionalidades/perfil/vistas/pagina_perfil.dart';
import '../funcionalidades/perfil/vistas/pagina_seguridad.dart';
import '../funcionalidades/qr/camara_qr.dart';
import '../funcionalidades/qr/qr_vm.dart';
import '../funcionalidades/qr/vistas/camara_dispositivo.dart';
import '../funcionalidades/qr/vistas/pagina_qr.dart';
import 'ajustes_sistema.dart';
import 'almacen_tokens_cifrado.dart';
import 'red/cliente_api.dart';

/// Nombres de las rutas. Navega con `context.go(Rutas.x)`, nunca con texto suelto.
abstract final class Rutas {
  static const inicio = '/';

  /// Primera pantalla: decide si hay sesión guardada (RF-09).
  static const arranque = '/arranque';

  static const crearCuenta = '/crear-cuenta';
  static const restablecerContrasena = '/restablecer-contrasena';
  static const misEventos = '/mis-eventos';
  static const perfil = '/perfil';

  /// Opciones del perfil, apiladas sobre las pantallas principales.
  static const informacionPersonal = '/perfil/informacion';
  static const seguridad = '/perfil/seguridad';
  static const ayuda = '/perfil/ayuda';

  /// Bandeja de avisos, apilada sobre las pantallas principales (RF-82).
  static const notificaciones = '/notificaciones';

  /// Escáner de entrega y devolución (RF-14).
  static const qr = '/qr';

  /// Detalle de un evento (RF-43.3). Para navegar usa [detalleDe].
  static const detalleEvento = '/eventos/:id';
  static String detalleDe(int id) => '/eventos/$id';

  /// Datos de un evento nuevo (RF-37) y, encima, su catálogo y su resumen.
  static const nuevoEvento = '/nuevo-evento';
  static const catalogo = '/nuevo-evento/catalogo';
  static const resumen = '/nuevo-evento/resumen';

  /// Pantalla de desarrollo (prueba de conexión y estilos).
  static const vitrina = '/vitrina';
}

RepositorioAutenticacion _repositorioAutenticacion() =>
    RepositorioAutenticacionApi(ServicioAutenticacion(ClienteApi()), const AlmacenTokensCifrado());

RepositorioEventosApi _repositorioEventos(RepositorioSesion sesion) =>
    RepositorioEventosApi(ServicioEventos(ClienteApi()), sesion);

RepositorioCatalogoApi _repositorioCatalogo(RepositorioSesion sesion) =>
    RepositorioCatalogoApi(ServicioCatalogo(ClienteApi()), sesion);

/// Pantallas apiladas sobre el formulario: reciben de él lo capturado.
GoRoute _rutaDeSolicitud(String ruta, Widget pagina) => GoRoute(
      path: ruta,
      redirect: (context, state) => state.extra is SolicitudVm ? null : Rutas.arranque,
      builder: (context, state) => ChangeNotifierProvider.value(value: state.extra! as SolicitudVm, child: pagina),
    );

RepositorioPerfilApi _repositorioPerfil(RepositorioSesion sesion) =>
    RepositorioPerfilApi(ServicioPerfil(ClienteApi()), sesion);

/// Mapa de navegación de la app (go_router).
/// Los parámetros permiten a las pruebas usar repositorios falsos.
GoRouter crearEnrutador({
  RepositorioAutenticacion? autenticacion,
  RepositorioRegistro? registro,
  RepositorioRecuperacion? recuperacion,
  RepositorioEventos? eventos,
  RepositorioPerfil? perfil,
  RepositorioDatosPersonales? datosPersonales,
  RepositorioContrasena? contrasena,
  RepositorioAyuda? ayuda,
  RepositorioDetalleEvento? detalle,
  RepositorioCancelaciones? cancelaciones,
  RepositorioDecisiones? decisiones,
  RepositorioCatalogo? catalogo,
  RepositorioFotos? fotos,
  RepositorioRecursos? recursos,
  RepositorioNuevaSolicitud? solicitudes,
  SelectorFechaHora elegirFecha = elegirFechaHora,
  RepositorioQr? qr,
  CrearCamara crearCamara = CamaraDispositivo.new,
  RepositorioAvisos? avisos,
}) {
  // Una sola para toda la app: así las peticiones que vencen a la vez comparten la renovación.
  final sesion = RepositorioSesion(ServicioAutenticacion(ClienteApi()), const AlmacenTokensCifrado());
  RepositorioAutenticacion repositorio() => autenticacion ?? _repositorioAutenticacion();
  final repositorioAvisos = avisos ?? RepositorioAvisosApi(ServicioAvisos(ClienteApi()), sesion);

  return GoRouter(
    initialLocation: Rutas.arranque,
    routes: [
      GoRoute(
        path: Rutas.arranque,
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => ArranqueVm(repositorio()),
          child: const PaginaArranque(),
        ),
      ),
      GoRoute(
        path: Rutas.inicio,
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => InicioSesionVm(repositorio()),
          child: const PaginaInicioSesion(),
        ),
      ),
      GoRoute(
        path: Rutas.crearCuenta,
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => CrearCuentaVm(registro ?? RepositorioRegistroApi(ServicioRegistro(ClienteApi()))),
          child: const PaginaCrearCuenta(),
        ),
      ),
      GoRoute(
        path: Rutas.restablecerContrasena,
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => RestablecerContrasenaVm(
            recuperacion ?? RepositorioRecuperacionApi(ServicioRecuperacion(ClienteApi())),
          ),
          child: const PaginaRestablecerContrasena(),
        ),
      ),
      // Fuera de la barra inferior: se abre encima de Mis eventos y "volver" regresa a la lista.
      GoRoute(
        path: Rutas.detalleEvento,
        redirect: (context, state) => int.tryParse(state.pathParameters['id']!) == null ? Rutas.arranque : null,
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => DetalleEventoVm(
            detalle ?? _repositorioEventos(sesion),
            int.parse(state.pathParameters['id']!),
            cancelaciones: cancelaciones ?? _repositorioEventos(sesion),
            decisiones: decisiones ?? _repositorioEventos(sesion),
          ),
          child: const PaginaDetalleEvento(),
        ),
      ),
      GoRoute(
        path: Rutas.notificaciones,
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => AvisosVm(repositorioAvisos),
          child: const PaginaNotificaciones(),
        ),
      ),
      GoRoute(
        path: Rutas.informacionPersonal,
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => InformacionPersonalVm(datosPersonales ?? _repositorioPerfil(sesion)),
          child: const PaginaInformacionPersonal(),
        ),
      ),
      GoRoute(
        path: Rutas.seguridad,
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => SeguridadVm(contrasena ?? _repositorioPerfil(sesion)),
          child: const PaginaSeguridad(),
        ),
      ),
      GoRoute(
        path: Rutas.ayuda,
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => AyudaVm(ayuda ?? _repositorioPerfil(sesion)),
          child: const PaginaAyuda(),
        ),
      ),
      // El catálogo se apila sobre el formulario: al volver, lo escrito sigue ahí.
      GoRoute(
        path: Rutas.nuevoEvento,
        builder: (context, state) => MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => NuevoEventoVm(
                catalogo ?? _repositorioCatalogo(sesion),
                fotos: fotos ?? RepositorioFotosApi(ServicioFotos(ClienteApi()), sesion),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => SolicitudVm(
                context.read<NuevoEventoVm>(),
                recursos ?? _repositorioCatalogo(sesion),
                solicitudes ?? _repositorioEventos(sesion),
              ),
            ),
          ],
          child: PaginaNuevoEvento(elegirFecha: elegirFecha),
        ),
      ),
      _rutaDeSolicitud(Rutas.catalogo, const PaginaCatalogo()),
      _rutaDeSolicitud(Rutas.resumen, const PaginaResumen()),
      // Pantallas con sesión: comparten la barra inferior y cada pestaña conserva su estado.
      StatefulShellRoute.indexedStack(
        builder: (context, state, pestanas) => ChangeNotifierProvider(
          create: (_) => ContadorAvisosVm(repositorioAvisos),
          child: MarcoNavegacion(pestanas: pestanas),
        ),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Rutas.misEventos,
              // Sin nombre (p. ej. al recargar en desarrollo) vuelve al arranque,
              // que lo recupera de la sesión guardada.
              redirect: (context, state) => state.extra is String ? null : Rutas.arranque,
              builder: (context, state) => ChangeNotifierProvider(
                create: (_) => MisEventosVm(eventos ?? _repositorioEventos(sesion)),
                child: PaginaMisEventos(nombre: state.extra! as String),
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Rutas.qr,
              builder: (context, state) => ChangeNotifierProvider(
                create: (_) => QrVm(
                  qr ?? RepositorioQrApi(ServicioQr(ClienteApi()), sesion, const AlmacenTokensCifrado()),
                ),
                child: PaginaQr(crearCamara: crearCamara, abrirAjustes: abrirAjustesDelSistema),
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Rutas.perfil,
              builder: (context, state) => ChangeNotifierProvider(
                create: (_) => PerfilVm(
                  repositorio(),
                  perfil: perfil ?? _repositorioPerfil(sesion),
                  eventos: eventos ?? _repositorioEventos(sesion),
                  // El mismo conteo que enciende la campana.
                  contarAvisos: () async => (await repositorioAvisos.avisos()).sinLeer,
                ),
                child: const PaginaPerfil(),
              ),
            ),
          ]),
        ],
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
}
