import 'package:flutter/services.dart';

/// Abre los ajustes de esta app en el sistema, para dar un permiso que se negó.
/// El otro lado está en `MainActivity.kt` y `AppDelegate.swift`.
Future<void> abrirAjustesDelSistema() => const MethodChannel('ecuishare/ajustes').invokeMethod<void>('abrir');
