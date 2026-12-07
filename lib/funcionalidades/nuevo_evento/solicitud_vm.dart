import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../datos/modelos/area_asignada.dart';
import '../../datos/modelos/espacio_no_disponible.dart';
import '../../datos/modelos/funcion_no_disponible.dart';
import '../../datos/modelos/intervalo_rechazado.dart';
import '../../datos/modelos/nueva_solicitud.dart';
import '../../datos/modelos/recurso.dart';
import '../../datos/modelos/sesion_vencida.dart';
import '../../datos/modelos/solicitud_rechazada.dart';
import '../../datos/repositorios/repositorio_catalogo.dart';
import '../../datos/repositorios/repositorio_eventos.dart';
import 'nuevo_evento_vm.dart';

enum EstadoCatalogo { cargando, listo, error, noDisponible, intervaloRechazado, sesionVencida }

enum EstadoEnvio { listo, enviando, enviado, rechazado, error, noDisponible, sesionVencida }

enum EstadoReparto { cargando, listo, espacioNoDisponible, rechazado, error, noDisponible, sesionVencida }

/// Lo que se pide para el evento y su envío a aprobación (RF-38, RF-59, RF-68).
/// Vive mientras el formulario: así lo elegido no se pierde al ir y volver.
class SolicitudVm extends ChangeNotifier {
  SolicitudVm(this.evento, this._recursosDisponibles, this._registro);

  /// Los datos capturados en el formulario.
  final NuevoEventoVm evento;
  final RepositorioRecursos _recursosDisponibles;
  final RepositorioNuevaSolicitud _registro;

  EstadoCatalogo _estadoCatalogo = EstadoCatalogo.cargando;
  EstadoEnvio _estadoEnvio = EstadoEnvio.listo;
  List<Recurso> _recursos = const [];
  final _elegidos = <String, Eleccion>{};
  String? _avisoRechazo;
  String? _clave;
  String? _contenidoEnviado;
  String _busqueda = '';
  TipoRecurso? _tipo;
  int? _areaId;
  int? _categoriaId;

  /// Número de la consulta vigente: las respuestas anteriores se descartan.
  int _consulta = 0;

  EstadoReparto _estadoReparto = EstadoReparto.cargando;
  Map<String, List<AreaAsignada>> _reparto = const {};
  String? _avisoReparto;
  int _consultaReparto = 0;

  EstadoCatalogo get estadoCatalogo => _estadoCatalogo;
  EstadoEnvio get estadoEnvio => _estadoEnvio;
  List<Recurso> get recursos => _recursos;

  /// Lo escrito en el buscador.
  String get busqueda => _busqueda;

  /// Equipos o material; `null` son todos.
  TipoRecurso? get tipo => _tipo;
  int? get areaId => _areaId;
  int? get categoriaId => _categoriaId;

  /// Hay un área o una categoría elegida en el panel de filtros.
  bool get hayFiltros => _areaId != null || _categoriaId != null;

  /// Los que cumplen a la vez todo lo activo (RF-38.4). Lo elegido no depende de esto.
  List<Recurso> get recursosVisibles {
    final texto = _normalizado(_busqueda);
    return [
      for (final recurso in _recursos)
        if ((_tipo == null || recurso.tipo == _tipo) &&
            (_areaId == null || recurso.areas.any((area) => area.id == _areaId)) &&
            (_categoriaId == null || recurso.categoriaId == _categoriaId) &&
            [recurso.nombre, recurso.caracteristicas, recurso.numeroInventario, ...recurso.numerosInventario]
                .any((dato) => _normalizado(dato).contains(texto)))
          recurso,
    ];
  }

  /// Áreas con unidades en el catálogo cargado (id y nombre), por orden alfabético.
  Map<int, String> get areas => _porNombre({
        for (final recurso in _recursos)
          for (final area in recurso.areas) area.id: area.nombre,
      });

  /// Categorías presentes en el catálogo cargado.
  Map<int, String> get categorias =>
      _porNombre({for (final recurso in _recursos) recurso.categoriaId: recurso.categoria});

  void buscar(String texto) {
    _busqueda = texto;
    notifyListeners();
  }

  void elegirTipo(TipoRecurso? tipo) {
    _tipo = tipo;
    notifyListeners();
  }

  void filtrarPorArea(int? id) {
    _areaId = id;
    notifyListeners();
  }

  void filtrarPorCategoria(int? id) {
    _categoriaId = id;
    notifyListeners();
  }

  void limpiarFiltros() {
    _areaId = null;
    _categoriaId = null;
    notifyListeners();
  }
  List<Eleccion> get elegidos => List.unmodifiable(_elegidos.values);

  /// La explicación del servidor cuando [estadoEnvio] es [EstadoEnvio.rechazado].
  String? get avisoRechazo => _avisoRechazo;

  EstadoReparto get estadoReparto => _estadoReparto;

  /// La explicación del servidor cuando [estadoReparto] es [EstadoReparto.rechazado].
  String? get avisoReparto => _avisoReparto;

  /// De qué áreas viene lo elegido de [recurso] (RF-39).
  List<AreaAsignada> procedenciaDe(Recurso recurso) => _reparto[recurso.clave] ?? const [];

  /// No se confirma sin haber visto de dónde viene lo elegido y que el espacio sigue libre.
  bool get puedeConfirmar => _estadoReparto == EstadoReparto.listo;

  /// Enviar lo elegido le quita unidades a otra persona (RF-64): se pide confirmación.
  bool get quitaUnidades => _solicitud().quitaUnidades;

  /// Cuántas unidades de lo elegido de [recurso] se pueden cubrir (RF-67).
  int cubiertoDe(Recurso recurso) => procedenciaDe(recurso).fold(0, (total, area) => total + area.cantidad);

  /// Alguien apartó unidades después de elegirlas (RF-67).
  bool get hayFaltante =>
      _estadoReparto == EstadoReparto.listo &&
      _elegidos.values.any((eleccion) => cubiertoDe(eleccion.recurso) < eleccion.cantidad);

  /// El reparto es del servidor y no aparta nada: se pide cada vez que se abre el resumen.
  /// También sirve para "Reintentar".
  Future<void> cargarReparto() async {
    _descartarReparto();
    final consulta = _consultaReparto;
    notifyListeners();
    final solicitud = _solicitud();
    var reparto = const <String, List<AreaAsignada>>{};
    var estado = EstadoReparto.listo;
    String? aviso;
    try {
      final areas = await _registro.reparto(solicitud);
      reparto = {
        for (final (indice, eleccion) in solicitud.elegidos.indexed) eleccion.recurso.clave: areas[indice],
      };
    } on EspacioNoDisponible {
      estado = EstadoReparto.espacioNoDisponible;
    } on SolicitudRechazada catch (rechazo) {
      aviso = rechazo.mensaje;
      estado = EstadoReparto.rechazado;
    } on SesionVencida {
      estado = EstadoReparto.sesionVencida;
    } on FuncionNoDisponible {
      estado = EstadoReparto.noDisponible;
    } on Object {
      estado = EstadoReparto.error;
    }
    if (consulta != _consultaReparto) return;
    _reparto = reparto;
    _avisoReparto = aviso;
    _estadoReparto = estado;
    notifyListeners();
  }

  /// Tras elegir otro espacio: el rechazo anterior ya no aplica.
  Future<void> revisarEspacio() {
    _estadoEnvio = EstadoEnvio.listo;
    return cargarReparto();
  }

  /// Lo elegido o las fechas cambiaron: lo consultado ya no corresponde.
  void _descartarReparto() {
    _consultaReparto++;
    _reparto = const {};
    _estadoReparto = EstadoReparto.cargando;
  }

  int cantidadDe(Recurso recurso) => _elegidos[recurso.clave]?.cantidad ?? 0;

  /// Nunca sube más allá de las libres más las de prioridad; en cero deja de estar elegido.
  void cambiarCantidad(Recurso recurso, int cantidad) {
    // Si ya se pedían más de las que quedan, se puede bajar de una en una.
    final tope = max(recurso.solicitables, cantidadDe(recurso));
    final nueva = cantidad.clamp(0, tope);
    if (nueva == 0) {
      _elegidos.remove(recurso.clave);
    } else {
      _elegidos[recurso.clave] = Eleccion(recurso, nueva);
    }
    _estadoEnvio = EstadoEnvio.listo;
    _descartarReparto();
    notifyListeners();
  }

  /// La disponibilidad es del intervalo actual. También sirve para "Reintentar".
  Future<void> cargar() async {
    final consulta = ++_consulta;
    _descartarReparto();
    _estadoCatalogo = EstadoCatalogo.cargando;
    _estadoEnvio = EstadoEnvio.listo;
    notifyListeners();
    var recursos = const <Recurso>[];
    var estado = EstadoCatalogo.listo;
    try {
      recursos = await _recursosDisponibles.recursosDisponibles(evento.recogida!, evento.devolucion!);
    } on SesionVencida {
      estado = EstadoCatalogo.sesionVencida;
    } on FuncionNoDisponible {
      estado = EstadoCatalogo.noDisponible;
    } on IntervaloRechazado {
      estado = EstadoCatalogo.intervaloRechazado;
    } on Object {
      estado = EstadoCatalogo.error;
    }
    if (consulta != _consulta) return;
    _recursos = List.unmodifiable(recursos);
    _estadoCatalogo = estado;
    if (estado == EstadoCatalogo.listo) {
      _conservarSeleccion();
      _ajustarFiltros();
    }
    notifyListeners();
  }

  /// Lo elegido no se reduce solo aunque ya no alcance: quien pide lo decide (RF-67).
  void _conservarSeleccion() {
    final vigentes = {for (final recurso in _recursos) recurso.clave: recurso};
    final agotados = <Recurso>[];
    for (final MapEntry(key: clave, value: eleccion) in _elegidos.entries.toList()) {
      var recurso = vigentes[clave];
      if (recurso == null) agotados.add(recurso = eleccion.recurso.sinLibres());
      _elegidos[clave] = Eleccion(recurso, eleccion.cantidad);
    }
    _recursos = List.unmodifiable([..._recursos, ...agotados]);
  }

  /// Un filtro que ya no existe en el catálogo dejaría la lista vacía sin poder verlo en el panel.
  void _ajustarFiltros() {
    if (!areas.containsKey(_areaId)) _areaId = null;
    if (!categorias.containsKey(_categoriaId)) _categoriaId = null;
  }

  Future<void> confirmar() async {
    if (_estadoEnvio == EstadoEnvio.enviando) return;
    // Con faltante se envía además con cuánto se aceptó continuar.
    final solicitud = _solicitud(
      hayFaltante
          ? [
              for (final Eleccion(:recurso, :cantidad) in elegidos)
                Eleccion(recurso, cantidad, aceptada: cubiertoDe(recurso) < cantidad ? cubiertoDe(recurso) : null),
            ]
          : null,
    );
    _prepararClave(solicitud);
    _estadoEnvio = EstadoEnvio.enviando;
    notifyListeners();
    try {
      await _registro.registrar(solicitud, clave: _clave!);
      _estadoEnvio = EstadoEnvio.enviado;
    } on SolicitudRechazada catch (rechazo) {
      _avisoRechazo = rechazo.mensaje;
      // El servidor recuerda el rechazo con esa clave: el siguiente intento lleva otra.
      _contenidoEnviado = null;
      _estadoEnvio = EstadoEnvio.rechazado;
    } on SesionVencida {
      _estadoEnvio = EstadoEnvio.sesionVencida;
    } on FuncionNoDisponible {
      _estadoEnvio = EstadoEnvio.noDisponible;
    } on Object {
      _estadoEnvio = EstadoEnvio.error;
    }
    notifyListeners();
    // Pudo bajar otra vez la disponibilidad: se muestra cómo quedó para decidir de nuevo.
    if (_estadoEnvio == EstadoEnvio.rechazado) await cargarReparto();
  }

  NuevaSolicitud _solicitud([List<Eleccion>? aceptados]) => NuevaSolicitud(
        nombre: evento.nombre.trim(),
        objetivo: evento.objetivo.trim(),
        justificacion: evento.justificacion.trim(),
        inicio: evento.inicio!,
        fin: evento.fin!,
        recogida: evento.recogida!,
        devolucion: evento.devolucion!,
        espacio: evento.espacio!,
        elegidos: aceptados ?? elegidos,
      );

  /// Reintentar lo mismo repite la clave, para no crear una segunda solicitud.
  void _prepararClave(NuevaSolicitud solicitud) {
    final contenido = jsonEncode(solicitud.toJson());
    if (contenido == _contenidoEnviado) return;
    _contenidoEnviado = contenido;
    final azar = Random.secure();
    _clave = 'app-${List.generate(16, (_) => azar.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
  }
}

/// Para comparar sin distinguir mayúsculas ni acentos ("camara" encuentra "Cámara").
String _normalizado(String texto) {
  var limpio = texto.trim().toLowerCase();
  for (final MapEntry(key: sinAcento, value: acentuadas) in _acentos.entries) {
    limpio = limpio.replaceAll(acentuadas, sinAcento);
  }
  return limpio;
}

/// La ñ es otra letra, no una n acentuada.
final _acentos = {
  'a': RegExp('[áàäâ]'),
  'e': RegExp('[éèëê]'),
  'i': RegExp('[íìïî]'),
  'o': RegExp('[óòöô]'),
  'u': RegExp('[úùüû]'),
};

Map<int, String> _porNombre(Map<int, String> opciones) => Map.fromEntries(
      opciones.entries.toList()..sort((a, b) => _normalizado(a.value).compareTo(_normalizado(b.value))),
    );
