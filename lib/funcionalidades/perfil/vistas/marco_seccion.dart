import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/estado_vacio.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';
import '../estado_carga.dart';

/// Pantalla abierta desde el menú del perfil: barra con regreso y contenido con scroll.
class MarcoSeccion extends StatelessWidget {
  const MarcoSeccion({super.key, required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: TextosApp.volver,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const FaIcon(IconosApp.volver, size: Dimensiones.iconoM),
        ),
        title: Text(titulo),
      ),
      body: SafeArea(
        child: SingleChildScrollView(padding: const EdgeInsets.all(Dimensiones.espacioL), child: child),
      ),
    );
  }
}

/// Lo que se ve mientras no hay contenido: carga, fallo con "Reintentar" o función no disponible.
class SinContenido extends StatelessWidget {
  const SinContenido({super.key, required this.estado, required this.alReintentar});

  final EstadoCarga estado;
  final VoidCallback alReintentar;

  @override
  Widget build(BuildContext context) {
    if (estado != EstadoCarga.error && estado != EstadoCarga.noDisponible) {
      return const Center(child: CircularProgressIndicator());
    }
    return EstadoVacio(
      icono: IconosApp.sinConexion,
      titulo: estado == EstadoCarga.error ? TextosApp.errorConexion : TextosApp.funcionNoDisponible,
      accion: BotonApp(texto: TextosApp.reintentar, alPresionar: alReintentar),
    );
  }
}
