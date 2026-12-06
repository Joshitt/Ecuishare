import 'package:go_router/go_router.dart';

import '../funcionalidades/diagnostico/vistas/pagina_vitrina.dart';

/// Nombres de las rutas. Navega con `context.go(Rutas.x)`, nunca con texto suelto.
abstract final class Rutas {
  static const inicio = '/';
}

/// Mapa de navegación de la app (go_router).
GoRouter crearEnrutador() => GoRouter(
      initialLocation: Rutas.inicio,
      routes: [
        GoRoute(
          path: Rutas.inicio,
          builder: (context, state) => const PaginaVitrina(),
        ),
      ],
    );
