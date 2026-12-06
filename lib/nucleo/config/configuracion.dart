/// ★ ÚNICO lugar de la conexión de la app.
///
/// La app NO se conecta a la base de datos: solo conoce la URL de la API
/// (Laravel), y el backend es el único que toca la BD.
///
/// Los valores se leen al compilar desde `config/entornos/*.json`:
///
///   flutter run --dart-define-from-file=config/entornos/local.json
///   flutter run --dart-define-from-file=config/entornos/vps.json
///
/// Sin archivo se usa el entorno local por omisión.
abstract final class Configuracion {
  /// Nombre del entorno: `local`, `pruebas-vps` o `produccion`.
  static const entorno = String.fromEnvironment('ENTORNO', defaultValue: 'local');

  /// Servidor de la API, sin la ruta `/api/v1`.
  static const urlServidor = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8086',
  );

  /// Prefijo de todos los endpoints (ver `routes/api.php` del backend).
  static const rutaApi = '/api/v1';

  static bool get esProduccion => entorno == 'produccion';

  /// Servidor sin esquema, para mostrarlo en pantalla (p. ej. `69.6.203.178`).
  static String get servidor => Uri.parse(urlServidor).authority;
}
