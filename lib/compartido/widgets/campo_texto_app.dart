import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    this.error,
    this.alSalir,
    this.maximo,
    this.sugerencia,
    this.capitalizacion = TextCapitalization.none,
    this.margenInferiorVisible,
    this.etiquetaArriba = false,
    this.marcarError = false,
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

  /// Mensaje que se muestra bajo el campo, con icono de alerta.
  final String? error;

  /// Se llama cuando el campo pierde el foco.
  final VoidCallback? alSalir;

  /// Máximo de caracteres que se pueden escribir.
  final int? maximo;

  /// Texto de ejemplo dentro del campo vacío.
  final String? sugerencia;
  final TextCapitalization capitalizacion;

  /// Espacio bajo el campo que el teclado no debe tapar cuando tiene el foco.
  final double? margenInferiorVisible;

  /// Estilo del inicio de sesión (Movil.txt): etiqueta sobre un campo alto y más redondeado.
  final bool etiquetaArriba;

  /// Borde de error sin mensaje, cuando el aviso está bajo otro campo (RF-04).
  final bool marcarError;

  @override
  State<CampoTextoApp> createState() => _CampoTextoAppState();
}

class _CampoTextoAppState extends State<CampoTextoApp> {
  late bool _oculto = widget.esContrasena;

  /// El borde del tema con las esquinas del estilo [CampoTextoApp.etiquetaArriba].
  InputBorder? _redondeado(InputBorder? borde) => widget.etiquetaArriba && borde is OutlineInputBorder
      ? borde.copyWith(borderRadius: BorderRadius.circular(Dimensiones.radioL))
      : null;

  @override
  Widget build(BuildContext context) {
    final bordes = Theme.of(context).inputDecorationTheme;
    final campo = TextFormField(
      controller: widget.controlador,
      obscureText: _oculto,
      keyboardType: widget.teclado,
      textInputAction: widget.accionTeclado,
      validator: widget.validador,
      onChanged: widget.alCambiar,
      textCapitalization: widget.capitalizacion,
      inputFormatters: [if (widget.maximo != null) LengthLimitingTextInputFormatter(widget.maximo)],
      enabled: widget.habilitado,
      scrollPadding: const EdgeInsets.all(20).copyWith(bottom: widget.margenInferiorVisible),
      decoration: InputDecoration(
        labelText: widget.etiquetaArriba ? null : widget.etiqueta,
        constraints: widget.etiquetaArriba ? const BoxConstraints(minHeight: Dimensiones.alturaCampo) : null,
        border: _redondeado(bordes.border),
        enabledBorder: _redondeado(widget.marcarError ? bordes.errorBorder : bordes.enabledBorder),
        focusedBorder: _redondeado(widget.marcarError ? bordes.focusedErrorBorder : bordes.focusedBorder),
        errorBorder: _redondeado(bordes.errorBorder),
        focusedErrorBorder: _redondeado(bordes.focusedErrorBorder),
        hintText: widget.sugerencia,
        helperText: widget.ayuda,
        error: widget.error == null ? null : _Error(widget.error!),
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
    final conSalida = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (conFoco) {
        if (!conFoco) widget.alSalir?.call();
      },
      child: campo,
    );
    if (!widget.etiquetaArriba) return conSalida;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Dimensiones.espacioS,
      children: [
        // El lector de pantalla la anuncia junto con el campo, no suelta.
        ExcludeSemantics(child: Text(widget.etiqueta, style: Theme.of(context).textTheme.titleSmall)),
        Semantics(label: widget.etiqueta, child: conSalida),
      ],
    );
  }
}

class _Error extends StatelessWidget {
  const _Error(this.mensaje);

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      children: [
        FaIcon(IconosApp.error, size: Dimensiones.iconoS, color: tema.colorScheme.error),
        const SizedBox(width: Dimensiones.espacioXs),
        Expanded(child: Text(mensaje, style: tema.textTheme.bodySmall?.copyWith(color: tema.colorScheme.error))),
      ],
    );
  }
}
