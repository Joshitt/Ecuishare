import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../nucleo/iconos.dart';
import '../../nucleo/tema/dimensiones.dart';

/// Campo de texto estándar. Con [esContrasena] oculta el texto y agrega el
/// botón para mostrarlo.
class CampoTextoApp extends StatefulWidget {
  const CampoTextoApp({
    super.key,
    required this.etiqueta,
    this.controlador,
    this.icono,
    this.ayuda,
    this.esContrasena = false,
    this.teclado,
    this.accionTeclado,
    this.validador,
    this.alCambiar,
    this.habilitado = true,
  });

  final String etiqueta;
  final TextEditingController? controlador;
  final FaIconData? icono;
  final String? ayuda;
  final bool esContrasena;
  final TextInputType? teclado;
  final TextInputAction? accionTeclado;
  final FormFieldValidator<String>? validador;
  final ValueChanged<String>? alCambiar;
  final bool habilitado;

  @override
  State<CampoTextoApp> createState() => _CampoTextoAppState();
}

class _CampoTextoAppState extends State<CampoTextoApp> {
  late bool _oculto = widget.esContrasena;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controlador,
      obscureText: _oculto,
      keyboardType: widget.teclado,
      textInputAction: widget.accionTeclado,
      validator: widget.validador,
      onChanged: widget.alCambiar,
      enabled: widget.habilitado,
      decoration: InputDecoration(
        labelText: widget.etiqueta,
        helperText: widget.ayuda,
        prefixIcon: widget.icono == null
            ? null
            : Padding(
                padding: const EdgeInsets.all(Dimensiones.espacioM),
                child: FaIcon(widget.icono, size: Dimensiones.iconoS),
              ),
        suffixIcon: widget.esContrasena
            ? IconButton(
                onPressed: () => setState(() => _oculto = !_oculto),
                icon: FaIcon(
                  _oculto ? IconosApp.mostrar : IconosApp.ocultar,
                  size: Dimensiones.iconoS,
                ),
              )
            : null,
      ),
    );
  }
}
