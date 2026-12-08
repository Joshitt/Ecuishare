import 'package:flutter/material.dart';

/// Cómo se le pide a la persona una fecha con hora; las pruebas usan uno falso.
typedef SelectorFechaHora = Future<DateTime?> Function(BuildContext context, DateTime? actual);

/// Calendario y reloj del sistema. Devuelve null si se cancela cualquiera de los dos.
Future<DateTime?> elegirFechaHora(BuildContext context, DateTime? actual) async {
  final ahora = DateTime.now();
  final hoy = DateUtils.dateOnly(ahora);
  final dia = await showDatePicker(
    context: context,
    initialDate: actual == null || actual.isBefore(hoy) ? hoy : actual,
    firstDate: hoy,
    lastDate: DateTime(hoy.year + 2, hoy.month, hoy.day),
  );
  if (dia == null || !context.mounted) return null;
  final hora = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(actual ?? ahora));
  if (hora == null) return null;
  return DateTime(dia.year, dia.month, dia.day, hora.hour, hora.minute);
}
