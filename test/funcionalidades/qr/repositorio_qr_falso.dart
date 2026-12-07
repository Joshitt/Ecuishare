import 'dart:async';

import 'package:app/datos/modelos/entrega_qr.dart';
import 'package:app/datos/modelos/qr_pendiente.dart';
import 'package:app/datos/repositorios/repositorio_qr.dart';

const codigo = '0123456789abcdef0123456789abcdef';
const otroCodigo = 'ffffffffffffffffffffffffffffffff';

const entrega = EntregaQr(
  confirmacion: 'f1rm4',
  articulos: [
    ArticuloEntrega(nombre: 'Proyector', cantidad: 2, excluidas: 1, motivo: 'Sin cable'),
    ArticuloEntrega(nombre: 'Mesa', cantidad: 4),
  ],
);

const devolucion = EntregaQr(
  confirmacion: 'f1rm4',
  esDevolucion: true,
  devueltos: [
    ArticuloDevolucion(nombre: 'Proyector', cantidad: 2, condicion: CondicionDevolucion.bien),
    ArticuloDevolucion(nombre: 'Bocina', cantidad: 1, condicion: CondicionDevolucion.danado, nota: 'Golpe en la tapa'),
    ArticuloDevolucion(nombre: 'Mesa', cantidad: 3, condicion: CondicionDevolucion.noDevuelto, nota: 'Siguen en el aula'),
  ],
);

class RepositorioQrFalso implements RepositorioQr {
  /// Lo que responde el servidor; con [fallo] se lanza eso.
  EntregaQr respuesta = entrega;
  Object? fallo;

  /// Si tiene valor, las peticiones esperan a que se complete.
  Completer<void>? espera;

  final validados = <String>[];
  final aceptaciones = <({String codigo, String confirmacion, String clave})>[];
  QrPendiente? guardado;
  bool falloAlGuardar = false;

  /// Lo que había guardado al momento de mandar la aceptación.
  QrPendiente? guardadoAlAceptar;

  @override
  Future<EntregaQr> validar(String codigo) async {
    validados.add(codigo);
    await espera?.future;
    if (fallo != null) throw fallo!;
    return respuesta;
  }

  @override
  Future<void> aceptar(String codigo, {required String confirmacion, required String clave}) async {
    guardadoAlAceptar = guardado;
    aceptaciones.add((codigo: codigo, confirmacion: confirmacion, clave: clave));
    await espera?.future;
    if (fallo != null) throw fallo!;
  }

  @override
  Future<QrPendiente?> pendiente() async => guardado;

  @override
  Future<void> guardarPendiente(QrPendiente pendiente) async {
    if (falloAlGuardar) throw Exception('almacén');
    guardado = pendiente;
  }

  @override
  Future<void> borrarPendiente() async => guardado = null;
}
