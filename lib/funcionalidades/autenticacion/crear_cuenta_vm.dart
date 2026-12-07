import 'package:flutter/foundation.dart';

import '../../datos/modelos/correo_repetido.dart';
import '../../datos/modelos/datos_registro.dart';
import '../../datos/modelos/demasiados_intentos.dart';
import '../../datos/modelos/dominio_no_autorizado.dart';
import '../../datos/modelos/institucion_sin_servicio.dart';
import '../../datos/repositorios/repositorio_registro.dart';
import '../../nucleo/textos.dart';

/// Campos que pueden mostrar un error.
enum CampoRegistro { nombre, apellidos, correo, contrasena, confirmacion }

/// Estado de la pantalla "Crear cuenta" (RF-56).
class CrearCuentaVm extends ChangeNotifier {
  CrearCuentaVm(this._repositorio);

  final RepositorioRegistro _repositorio;

  static final _formatoCorreo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const maximoContrasena = 20;
  // De 8 a 20 caracteres, con una letra y un número.
  static final _formatoContrasena = RegExp(r'^(?=.*\p{L})(?=.*\d).{8,20}$', unicode: true);

  String _nombre = '';
  String _apellidos = '';
  String _correo = '';
  String _contrasena = '';
  String _confirmacion = '';
  bool _aceptaTerminos = false;
  String _telefono = '';

  bool _cargando = false;
  bool _creada = false;
  String? _aviso;
  String? _rechazoCorreo;

  bool get cargando => _cargando;

  /// `true` cuando el servidor creó la cuenta; la vista muestra la confirmación.
  bool get creada => _creada;

  /// Fallo que no pertenece a ningún campo; `null` si no hay.
  String? get aviso => _aviso;

  /// La vista ofrece entonces el enlace "Iniciar sesión".
  bool get correoRepetido => _rechazoCorreo == TextosApp.correoYaRegistrado;

  bool get aceptaTerminos => _aceptaTerminos;

  /// Campos que ya pueden mostrar su error.
  final _revisados = <CampoRegistro>{};

  bool _esValido(CampoRegistro campo) => switch (campo) {
        CampoRegistro.nombre => _nombre.isNotEmpty,
        CampoRegistro.apellidos => _apellidos.isNotEmpty,
        CampoRegistro.correo => _formatoCorreo.hasMatch(_correo),
        CampoRegistro.contrasena => _formatoContrasena.hasMatch(_contrasena),
        CampoRegistro.confirmacion => _confirmacion == _contrasena,
      };

  /// El error que se muestra bajo el campo, o `null`.
  String? errorDe(CampoRegistro campo) {
    if (campo == CampoRegistro.correo && _rechazoCorreo != null) return _rechazoCorreo;
    if (!_revisados.contains(campo) || _esValido(campo)) return null;
    return switch (campo) {
      CampoRegistro.nombre || CampoRegistro.apellidos => TextosApp.errorNombre,
      CampoRegistro.correo => TextosApp.errorCorreo,
      CampoRegistro.contrasena => TextosApp.errorContrasena,
      CampoRegistro.confirmacion => TextosApp.errorConfirmacion,
    };
  }

  void salirDe(CampoRegistro campo) => _cambiar(() => _revisados.add(campo));

  bool get puedeEnviar =>
      !_cargando && _rechazoCorreo == null && _aceptaTerminos && CampoRegistro.values.every(_esValido);

  // Al escribir se oculta el error hasta salir del campo; la confirmación se compara en vivo.
  void cambiarNombre(String valor) => _escribir(CampoRegistro.nombre, () => _nombre = valor.trim());
  void cambiarApellidos(String valor) => _escribir(CampoRegistro.apellidos, () => _apellidos = valor.trim());
  void cambiarCorreo(String valor) => _escribir(CampoRegistro.correo, () {
        _correo = valor.trim();
        _rechazoCorreo = null;
      });
  void cambiarTelefono(String valor) => _telefono = valor.trim();
  void cambiarContrasena(String valor) => _escribir(CampoRegistro.contrasena, () => _contrasena = valor);
  void cambiarConfirmacion(String valor) => _cambiar(() {
        _confirmacion = valor;
        _revisados.add(CampoRegistro.confirmacion);
      });
  void aceptarTerminos(bool valor) => _cambiar(() => _aceptaTerminos = valor);

  void _escribir(CampoRegistro campo, VoidCallback cambio) => _cambiar(() {
        _revisados.remove(campo);
        cambio();
      });

  Future<void> enviar() async {
    _cambiar(() {
      _cargando = true;
      _aviso = null;
    });
    try {
      await _repositorio.registrar(DatosRegistro(
        nombre: _nombre,
        apellidos: _apellidos,
        correo: _correo,
        contrasena: _contrasena,
        telefono: _telefono,
      ));
      _creada = true;
    } on DominioNoAutorizado {
      _rechazoCorreo = TextosApp.correoNoDeInstitucion;
    } on CorreoRepetido {
      _rechazoCorreo = TextosApp.correoYaRegistrado;
    } on DemasiadosIntentos {
      _aviso = TextosApp.demasiadosIntentos;
    } on InstitucionSinServicio catch (e) {
      _aviso = e.mensaje;
    } on Object {
      _aviso = TextosApp.errorConexion;
    } finally {
      _cambiar(() => _cargando = false);
    }
  }

  void _cambiar(VoidCallback cambio) {
    cambio();
    notifyListeners();
  }
}
