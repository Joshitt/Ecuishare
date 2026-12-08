import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../compartido/widgets/boton_app.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Estado vacío de Mis eventos (Movil.txt): ilustración, título y el botón que crea un evento.
class TarjetaSinEventos extends StatelessWidget {
  const TarjetaSinEventos({super.key, required this.alAnadir});

  final VoidCallback alAnadir;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensiones.radioXl),
        side: const BorderSide(color: ColoresApp.borde),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Dimensiones.espacioL),
        child: Column(
          children: [
            const _Ilustracion(),
            const SizedBox(height: Dimensiones.espacioL),
            Text(
              TextosApp.sinEventosTitulo,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Dimensiones.espacioL),
            BotonApp(
              texto: TextosApp.anadirEvento,
              icono: IconosApp.agregar,
              tipo: TipoBoton.acceso,
              alPresionar: alAnadir,
            ),
          ],
        ),
      ),
    );
  }
}

/// Calendario con un "+" de adorno: no se puede tocar.
class _Ilustracion extends StatelessWidget {
  const _Ilustracion();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: Dimensiones.ilustracionTarjeta,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ColoresApp.fondoSuave,
              borderRadius: BorderRadius.circular(Dimensiones.radioIlustracion),
            ),
            child: const FaIcon(IconosApp.misEventos, size: Dimensiones.iconoXl, color: ColoresApp.secundario),
          ),
          const Positioned(
            right: -Dimensiones.espacioS,
            bottom: -Dimensiones.espacioS,
            child: CircleAvatar(
              radius: Dimensiones.radioInsignia,
              backgroundColor: ColoresApp.acento,
              child: FaIcon(IconosApp.agregar, size: Dimensiones.iconoS, color: ColoresApp.sobreColor),
            ),
          ),
        ],
      ),
    );
  }
}
