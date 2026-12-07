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

## Probar contra el backend local (paso a paso)

1. **Backend arriba.** Debe responder la API en `http://127.0.0.1:8086` y Mailpit en `http://127.0.0.1:8025`.
   Comprobación: `curl -i http://127.0.0.1:8086/api/v1/articulos` debe devolver `401` con `NO_AUTENTICADO`.
2. **Teléfono por USB** con la depuración USB autorizada (`adb devices` debe decir `device`, no `unauthorized`).
3. **Túnel al backend:** `adb reverse tcp:8086 tcp:8086`. Hay que repetirlo cada vez que se reconecta el cable.
4. **Correr la app:** `flutter run --dart-define-from-file=config/entornos/local.json`.
5. En la pantalla de desarrollo, botón **"Probar conexión con el servidor"**: verde = la app llega al backend.

Por Wi-Fi en vez de USB: crea `config/entornos/wifi.privado.json` (ignorado por git) con
`{"ENTORNO": "local-wifi", "API_URL": "http://<IP-de-tu-PC>:8086"}`. El backend debe escuchar en esa IP, no solo en 127.0.0.1.

## Cambiar de servidor

Solo se cambia el archivo `--dart-define-from-file`: `local.json` → `vps.json` → `produccion.json`.
El código de la app no se toca; la URL se lee únicamente en `lib/nucleo/config/configuracion.dart`.

## Correo (Mailpit hoy, correo real después)

La app **no envía ni conoce el correo**: lo envía el backend. Hoy los correos del backend local caen en Mailpit
(`http://127.0.0.1:8025`). Para pasar a correos reales se cambian las variables `MAIL_*` del backend
(`MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_SCHEME`, `MAIL_FROM_ADDRESS`); la app no cambia.
Con el VPS, la app solo usa `vps.json`.

## HTTP sin cifrar

Android bloquea `http://` por omisión. Solo en `debug` y `profile` se permite (`android/app/src/{debug,profile}/AndroidManifest.xml`);
`release` sigue exigiendo HTTPS (RNF-03).
