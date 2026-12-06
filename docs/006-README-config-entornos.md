# Entornos de la app

Cada archivo `.json` define a qué servidor apunta la app. **Solo contiene URLs, nunca claves ni tokens**,
por eso se puede subir a git.

| Archivo | Cuándo |
|---|---|
| `local.json` | Desarrollo contra tu backend local (teléfono por USB con `adb reverse tcp:8086 tcp:8086`) |
| `vps.json` | Pruebas contra el servidor VPS |
| `produccion.json.ejemplo` | Copia a `produccion.json` y pon el dominio HTTPS real cuando exista |
| `*.privado.json` | Ignorado por git. Úsalo para tu IP de Wi-Fi o pruebas personales |

```bash
flutter run --dart-define-from-file=config/entornos/local.json
flutter run --dart-define-from-file=config/entornos/vps.json
flutter build apk --debug --dart-define-from-file=config/entornos/vps.json
```
El widget `EtiquetaEntorno` muestra el entorno y el servidor cuando no es producción
(hoy en la vitrina; después en el inicio de sesión), para que nunca dudes a cuál estás apuntando.
Los valores se leen en `lib/nucleo/config/configuracion.dart`.
