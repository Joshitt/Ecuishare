# Flujo de trabajo: ramas, entornos y servidores

## 1. Lo primero: la app NO se conecta a la base de datos

No existe un archivo de "conexión a la BD" en la app, y no debe existir. La base de datos vive en el servidor
y solo la toca el backend (Laravel). La app solo conoce **la URL de la API**:

```
App Flutter ──▶ URL de la API ──▶ Laravel ──▶ Base de datos
   (aquí solo        (config/entornos/*.json)     (credenciales
    hay una URL)                                   solo en el servidor)
```

Si algún día la app llevara usuario y contraseña de la BD, cualquiera podría extraerlos del APK.
Lo que sí es buena práctica es **separar la URL por entorno**:

| Pieza | Archivo |
|---|---|
| URL y nombre del entorno (se leen al compilar) | `lib/nucleo/config/configuracion.dart` |
| Valores de cada entorno | `config/entornos/local.json`, `vps.json`, `produccion.json.ejemplo` |
| Cliente HTTP que usa esa URL | `lib/nucleo/red/cliente_api.dart` (pendiente: Fase 1) |

## 2. Cambiar de servidor sin tocar código

```bash
flutter run --dart-define-from-file=config/entornos/local.json     # backend en tu PC
flutter run --dart-define-from-file=config/entornos/vps.json       # servidor de pruebas (VPS)
flutter build apk --debug --dart-define-from-file=config/entornos/vps.json
```
El widget `EtiquetaEntorno` (`lib/compartido/widgets/etiqueta_entorno.dart`) muestra `Entorno: pruebas-vps · 69.6.203.178`
para que sepas a cuál apunta esa instalación. Hoy aparece en la vitrina; irá también en el login.
La URL queda dentro del APK: **un APK de local no sirve en el servidor y viceversa**, hay que compilar uno por entorno.

Reglas para los archivos de `config/entornos/`:
- Solo URLs y etiquetas. **Nunca contraseñas, tokens ni llaves.**
- Tu IP de Wi-Fi o pruebas personales van en `mi-wifi.privado.json` (ignorado por git).
- Producción: copia `produccion.json.ejemplo` a `produccion.json` cuando exista el dominio con HTTPS.

## 3. Ramas (la estrategia que describes es la correcta)

```
main            ← producción. Nadie trabaja aquí. Solo recibe merges ya probados.
  └─ pruebas    ← integración. Aquí se juntan y se comprueban los cambios.
       ├─ feature/rf-37-crear-evento
       ├─ feature/notificaciones-vps
       └─ fix/error-login
```

| Rama | Para qué | Apunta a |
|---|---|---|
| `main` | Lo que usan los usuarios reales. Protegida: sin push directo. | Servidor de producción |
| `pruebas` | Probar la integración antes de producción. | VPS de pruebas (o local) |
| `feature/*`, `fix/*` | Un cambio concreto. Nacen de `pruebas`. | Local |

Ciclo de un cambio:
```bash
git switch pruebas && git pull
git switch -c feature/rf-84-cancelar-evento        # 1. nace de pruebas
# ...programas y pruebas con config/entornos/local.json...
git add -A && git commit -m "RF-84: cancelar evento"
git push -u origin feature/rf-84-cancelar-evento
# 2. Pull request hacia `pruebas`, revisión, merge
# 3. Probar `pruebas` contra el VPS (vps.json)
# 4. Cuando todo está comprobado: pull request de `pruebas` hacia `main`
# 5. Etiquetar la versión:  git tag v1.0.0 && git push --tags
```
Correcciones urgentes en producción: ramas `hotfix/*` desde `main`; al terminar se mezclan en `main` **y** en `pruebas`.

Qué entorno usar en cada etapa:
1. Desarrollo de una feature → `local.json`.
2. Comprobación en `pruebas` → `vps.json`.
3. Release desde `main` → `produccion.json` (HTTPS).

## 4. Repositorio de la app

El repositorio ya está creado en `/home/jtorres/ECUISHARE/Movil/00Ecuishare_app`, con `main` y `pruebas`
en GitHub (remoto `origin`). `main` está protegida (solo entra por pull request) y `pruebas` es la rama por defecto.
Los comandos de git los ejecuta el desarrollador; Claude solo los propone.

Antes de cada commit comprueba `git status` y que no entren llaves (`*.jks`, `.env`, `key.properties`,
`*.privado.json`): ya están en `.gitignore`.

## 5. Backend y app tienen ramas distintas

El backend (`ecuishare-web3`) hoy despliega desde `feature/web-3-despliegue`. La app móvil es otro repositorio.
Conviene mantener el mismo esquema (`main` / `pruebas`) en ambos y acordar con el equipo del backend cuándo
su `pruebas` está en el VPS, porque la app de `pruebas` debe apuntar a esa versión.
Cuando el backend agregue endpoints, la fuente de verdad es su `routes/api.php` y sus controladores (no hay documento de contrato en la app).

## 6. Buenas prácticas rápidas
- Un commit = un cambio con sentido, con el RF en el mensaje (`RF-37: validar fechas`).
- Antes de cada merge: `flutter analyze` y `flutter test` sin errores.
- No subas `build/`, `.dart_tool/`, llaves ni `.env` (ya ignorados).
- Producción siempre con HTTPS. El VPS hoy es HTTP: en la Fase 1 se permitirá `usesCleartextTraffic`
  **solo** en `android/app/src/debug` y `profile`; el manifest de `release` no lo lleva.
