# Arquitectura de la app móvil (00Ecuishare_app)

Fecha: 05/12/2026. App nueva, desde cero, en `/home/jtorres/ECUISHARE/Movil/00Ecuishare_app`.

## 1. Decisiones tomadas

| Tema | Decisión |
|---|---|
| Patrón | **MVVM** (Modelo · Vista · VistaModelo), organizado **por funcionalidad** |
| Estado | `ChangeNotifier` con el paquete `provider` |
| Navegación | `go_router` |
| Iconos | Font Awesome (`font_awesome_flutter`), igual que la web |
| Tipografía | Roboto, incluida en `assets/fuentes/` |
| Tema | Solo claro, sin modo oscuro |
| Usuarios | Solo el usuario final (solicitante) |
| ID de la app | `com.ecuishare.app` (paquete Dart: `app`, imports `package:app/...`) |
| Plataformas | Android e iOS |
| Repositorio | Propio de la app móvil (la web es otro repositorio). Ramas `main` / `pruebas` / `feature/*` (ver `005-FLUJO-DE-TRABAJO.md`) |


## 3. Estructura de carpetas

```
00Ecuishare_app/
├── CLAUDE.md                       Reglas de trabajo para Claude Code
├── docs/                           Guías del proyecto (copias de ReadmesMovil)
├── config/entornos/                URL de la API por entorno (local, vps, producción)
├── assets/
│   ├── fuentes/                    Roboto Regular, Medium, Bold
│   └── imagenes/
├── lib/
│   ├── main.dart                   Arranque
│   ├── app.dart                    MaterialApp: tema y rutas
│   ├── nucleo/                     Lo transversal. Aquí se cambia todo.
│   │   ├── config/configuracion.dart   ★ conexión (URL y entorno)
│   │   ├── tema/colores.dart           ★ colores
│   │   ├── tema/tipografia.dart        tamaños y pesos de letra
│   │   ├── tema/dimensiones.dart       espacios, radios, tamaños de icono
│   │   ├── tema/tema.dart              ThemeData que une lo anterior
│   │   ├── iconos.dart                 ★ iconos
│   │   ├── textos.dart                 textos fijos
│   │   ├── rutas.dart                  navegación (go_router)
│   │   └── red/                        (pendiente) cliente HTTP, errores
│   ├── datos/                      MODELO, compartido entre funcionalidades (pendiente)
│   │   ├── modelos/                Articulo, Solicitud… con fromJson
│   │   ├── servicios/              una clase por grupo de endpoints
│   │   └── repositorios/           lo único que conocen las VistaModelo
│   ├── funcionalidades/            VISTA + VISTAMODELO, una carpeta por funcionalidad
│   │   ├── diagnostico/            vitrina de estilos (solo desarrollo)
│   │   ├── autenticacion/          (pendiente)
│   │   ├── catalogo/  solicitudes/  qr/  notificaciones/  perfil/   (pendientes)
│   └── compartido/widgets/         componentes estándar reutilizables
└── test/                           misma estructura que lib/
    └── reglas/                     pruebas que vigilan la metodología
```

Dentro de cada funcionalidad:
```
funcionalidades/catalogo/
├── catalogo_vm.dart                VistaModelo (ChangeNotifier)
└── vistas/
    ├── pagina_catalogo.dart        pantalla completa
    └── widgets/                    piezas usadas solo en esta funcionalidad
```

## 4. Flujo obligatorio de los datos

```
Vista  ──▶  VistaModelo  ──▶  Repositorio  ──▶  Servicio  ──▶  ClienteApi  ──▶  API Laravel  ──▶  BD
(widget)    (estado y         (datos ya          (un endpoint)   (HTTP, token,
            acciones)          convertidos)                       errores)
```

- La Vista **nunca** importa `package:http` ni llama a un servicio.
- La VistaModelo solo conoce repositorios (se le pasan en el constructor, para poder probarla con uno falso).
- La app **nunca** tiene credenciales de la base de datos: solo la URL de la API.

## 5. Los archivos "únicos"

| Para cambiar… | Edita solo… | Cómo se usa |
|---|---|---|
| Colores | `lib/nucleo/tema/colores.dart` | `ColoresApp.primario` |
| Iconos | `lib/nucleo/iconos.dart` | `FaIcon(IconosApp.catalogo)` |
| Letras | `lib/nucleo/tema/tipografia.dart` | `Theme.of(context).textTheme.titleMedium` |
| Espacios y radios | `lib/nucleo/tema/dimensiones.dart` | `Dimensiones.espacioM` |
| Estilo de botones, campos, barras | `lib/nucleo/tema/tema.dart` | Automático (lo heredan los widgets) |
| Textos fijos | `lib/nucleo/textos.dart` | `TextosApp.misEventos` |
| Servidor | `config/entornos/*.json` | `--dart-define-from-file=...` |

Los nombres de los colores e iconos dicen **para qué** se usan (`primario`, `error`, `escanearQr`),
no cómo se ven, para que sigan siendo correctos si cambias el valor.

**Regla vigilada por prueba:** `test/reglas/estilos_centralizados_test.dart` falla si fuera de
`lib/nucleo/` aparece `Color(0x…)`, `Colors.`, `Icons.`, `FontAwesomeIcons.`, `fontSize:` o `fontFamily:`,
o si una vista o widget compartido importa `package:http`.

## 6. Convenciones

| Qué | Convención | Ejemplo |
|---|---|---|
| Idioma | Español en código, comentarios y textos | `cargarArticulos()` |
| Archivos | `snake_case.dart` | `pagina_catalogo.dart` |
| Clases | `PascalCase` | `PaginaCatalogo` |
| Pantallas | prefijo `pagina_` / `Pagina` | `PaginaDetalleEvento` |
| VistaModelo | sufijo `_vm` / `Vm` | `catalogo_vm.dart` → `CatalogoVm` |
| Repositorios | prefijo `repositorio_` | `RepositorioSolicitudes` |
| Servicios | prefijo `servicio_` | `ServicioArticulos` |
| Widgets compartidos | sufijo `App` si envuelven uno de Material | `BotonApp`, `CampoTextoApp` |
| Constantes centrales | clase `abstract final` | `ColoresApp`, `IconosApp` |

## 7. Plan de trabajo

| Fase | Contenido | Estado |
|---|---|---|
| 0. Base | Tema, colores, iconos, tipografía, configuración, widgets, vitrina, prueba de reglas | Hecha (falta juntar en `pruebas`) |
| 1. Conexión | Cliente HTTP, errores, permiso de internet y HTTP solo en desarrollo | Pendiente |
| 2. Autenticación | Login, refresco, cierre de sesión, almacenamiento cifrado | Pendiente |
| 3. Catálogo | Artículos, filtros, búsqueda | Pendiente |
| 4. Solicitudes | Crear evento, mis eventos, detalle, cancelación | Pendiente |
| 5. QR | Entrega y devolución | Pendiente |
| 6. Notificaciones y perfil | Avisos y perfil | Pendiente |

Cada fase va en su rama `feature/*`, y entra a `pruebas` solo con `flutter analyze` y `flutter test` sin errores.

## 8. Comandos

```bash
cd /home/jtorres/ECUISHARE/Movil/00Ecuishare_app
flutter run --dart-define-from-file=config/entornos/vps.json   # correr contra el VPS
flutter analyze                                                 # revisar el código
flutter test                                                    # pruebas
```
En una app ya abierta: `r` recarga, `R` reinicia (cambios en colores o constantes),
`q` y `flutter run` otra vez si cambias `pubspec.yaml` o archivos de Android/iOS.
