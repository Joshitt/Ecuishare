import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../nucleo/red/cliente_api.dart';
import '../modelos/correo_repetido.dart';
import '../modelos/datos_registro.dart';
import '../modelos/demasiados_intentos.dart';
import '../modelos/dominio_no_autorizado.dart';
import '../modelos/institucion_sin_servicio.dart';

/// Endpoints del autorregistro.
class ServicioRegistro {
  ServicioRegistro(this._api);

  final ClienteApi _api;

  /// `POST /auth/registro`. La confirmación ya se comprobó en la pantalla.
  Future<void> registrar(DatosRegistro datos) async {
    final respuesta = await _api.post('/auth/registro', cuerpo: {
      'nombre': datos.nombre,
      'apellidos': datos.apellidos,
      'email': datos.correo,
      if (datos.telefono.isNotEmpty) 'telefono': datos.telefono,
      'password': datos.contrasena,
      'password_confirmation': datos.contrasena,
    });
    if (respuesta.statusCode == 201) return;
    if (respuesta.statusCode == 429) throw const DemasiadosIntentos();

    final error = _error(respuesta);
    final detalles = error?['detalles'] as Map<String, dynamic>?;
    if (error?['codigo'] == 'DOMINIO_NO_REGISTRADO' || (detalles?.containsKey('dominio') ?? false)) {
      throw const DominioNoAutorizado();
    }
    // La app ya valida el formato, así que un rechazo del correo es porque está repetido.
    if (detalles?.containsKey('email') ?? false) throw const CorreoRepetido();
    if (error?['codigo'] == 'INSTITUCION_NO_ACTIVA') {
      throw InstitucionSinServicio(error!['mensaje'] as String);
    }
    throw http.ClientException('Registro no completado: HTTP ${respuesta.statusCode}');
  }

  Map<String, dynamic>? _error(http.Response respuesta) =>
      (jsonDecode(respuesta.body) as Map<String, dynamic>)['error'] as Map<String, dynamic>?;
}
