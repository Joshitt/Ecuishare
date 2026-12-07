import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../nucleo/tema/dimensiones.dart';

/// Campo que se llena eligiendo (fecha o espacio), nunca escribiendo.
/// Sin [alTocar] queda deshabilitado.
class CampoSeleccion extends StatelessWidget {
  const CampoSeleccion({
    super.key,
    required this.etiqueta,
    required this.icono,
    required this.alTocar,
    this.valor,
    this.error,
    this.ayuda,
  });

  final String etiqueta;
  final FaIconData icono;
  final VoidCallback? alTocar;
  final String? valor;
  final String? error;
  final String? ayuda;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // Se suelta el campo de texto: si no, al cerrar el selector vuelve a él con el teclado.
      onTap: alTocar == null
          ? null
          : () {
              FocusManager.instance.primaryFocus?.unfocus();
              alTocar!();
            },
      borderRadius: BorderRadius.circular(Dimensiones.radioM),
      child: InputDecorator(
        isEmpty: valor == null,
        decoration: InputDecoration(
          enabled: alTocar != null,
          labelText: etiqueta,
          errorText: error,
          helperText: ayuda,
          prefixIcon: Padding(
            padding: const EdgeInsets.all(Dimensiones.espacioM),
            child: FaIcon(icono, size: Dimensiones.iconoS),
          ),
        ),
        child: valor == null ? null : Text(valor!, style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}
