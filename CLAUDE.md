# CLAUDE.md — App móvil Ecuishare (00Ecuishare_app)

App Flutter para el **usuario final** (solicitante) de Ecuishare: catálogo, eventos (solicitudes),
entrega y devolución por QR, notificaciones y perfil. Consume la API REST de Laravel (`/api/v1`).
Pantallas y RF de la app en `docs/Movil.txt`; documento completo de requerimientos en
`docs/Requerimientos funcionales_Solamente.txt`; arquitectura completa en `docs/011-ARQUITECTURA-MOVIL.md`.

## Metodología: historias verticales + prueba primero (inspirada en XP)

Flujo con tres skills del proyecto (`.claude/skills/`), que solo se invocan a mano:

```
/backlog   →   /historia   →   /pareja
  qué          qué exactamente     cómo
```

| Skill | Qué hace | Qué nunca hace |
|---|---|---|
| `/backlog` | Convierte una idea o módulo de `Movil.txt` en historias verticales de una línea (sin límite), con sus RF. | Inventar requerimientos, historias técnicas, estimaciones. |
| `/historia` | Toma **una** historia: 2–3 criterios Dado/Cuando/Entonces y un plan de ≤5 viñetas para aprobar. | Escribir código. Con más de 3 criterios, propone dividirla. |
| `/pareja` | Claude pilota, el desarrollador navega. Una prueba → rojo → código mínimo → verde, y se detiene. | Ejecutar git, editar pruebas para que pasen, agregar lo que no se pidió. |

Principios:
- **No inventar.** Lo que falta se pregunta, no se rellena.
- **Lo más simple que funcione.** Sin abstracciones "para el futuro" (dentro de la arquitectura de abajo).
- **Cortes verticales y pequeños.** Las historias atraviesan todas las capas; los pasos son una prueba y ~50 líneas.
- **Sugerir, no decidir.** Patrones, refactors y commits los decide el desarrollador.
- **Puntos de control explícitos.** Cada fase termina esperando aprobación.

Adaptado de hola-ai (Hola Mundo · Nicolas Schurmann, licencia MIT).

## Producto: contexto y decisiones del backlog (05/12/2026)

App móvil para el **usuario final**: crear eventos para solicitar equipo y espacios, seguirlos, y recibir
y devolver el equipo escaneando el QR que muestra la web del área. Las historias viven en el tablero, no aquí.

Decisiones caras de cambiar:
- La cuenta nueva queda **pendiente** hasta que el Administrador de Institución le asigna su nivel; antes no entra.
- La institución se identificará con un **código guardado en el dispositivo**: se deja preparado, sin integrar por ahora.
- Avisos por **notificación push** (RF-83), además de la bandeja interna.
- Sin red, el escaneo de QR se **encola** y se reintenta (RNF-14).
- Android 8+ e iOS 13+ (RNF-13).

RF modificados respecto al documento de requerimientos (prevalece esto):
- **RF-56.4:** el nivel no se asigna por el patrón del correo; lo asigna el Administrador de Institución
  desde la web tras recibir una notificación del registro.
- **RF-07:** el perfil muestra nombre, correo y teléfono (no área ni nivel); solo el teléfono es editable.
  Además incluye (sin RF): cambio de contraseña, que pide la actual y cierra las demás sesiones,
  y "Ayuda y soporte", cuyo contenido (preguntas frecuentes y contacto) viene del servidor.
- **RF-13.1 y RF-19.1:** no se elige el área antes; primero se escanea el QR y después se muestra la lista
  (con excluidos y su motivo) para confirmar.
- **RF-43.2:** Mis eventos solo separa "Próximos" y "Pasados"; no filtra por estado ni por fechas.
- **"Añadir evento"** es crear un evento (RF-37). El "código de invitación" de los diseños era solo de ejemplo.

## Forma de trabajo con Claude (obligatorio)

- **Haz solo el paso que se pide y detente.** No adelantes fases, archivos, paquetes ni configuración extra.
  Si algo más es necesario, dilo y pregunta.
- **Git lo ejecuta el desarrollador.** Claude no corre `git add/commit/push/merge/rm/switch` ni nada que
  cambie el repositorio: propone los comandos exactos y el mensaje de commit para que él los revise y ejecute.
- **Copiar, no mover.** Al traer archivos de otra carpeta (p. ej. `ReadmesMovil`), copia; nunca muevas ni borres el original.
- **Antes de decir "listo":** `flutter analyze` sin problemas y `flutter test` en verde. Si no se pudo
  verificar algo (p. ej. en un teléfono), dilo explícitamente.
- Al terminar, lista qué archivos se crearon, cuáles se modificaron y qué revisar.
- Responde en español.

## Comandos

```bash
flutter run --dart-define-from-file=config/entornos/vps.json   # app contra el VPS de pruebas
flutter run --dart-define-from-file=config/entornos/local.json # app contra el backend local (adb reverse tcp:8086 tcp:8086)
flutter analyze
flutter test
flutter test test/reglas                                       # solo las reglas de la metodología
```

## Arquitectura: MVVM por funcionalidad

```
lib/
├── nucleo/            transversal: config, tema, iconos, textos, rutas, red
├── datos/             MODELO: modelos (fromJson), servicios (endpoints), repositorios
├── funcionalidades/   VISTA + VISTAMODELO: <funcionalidad>/<funcionalidad>_vm.dart y vistas/
└── compartido/widgets componentes estándar (BotonApp, CampoTextoApp, TarjetaApp, EstadoVacio, AvisoLinea…)
```

Flujo obligatorio: **Vista → VistaModelo → Repositorio → Servicio → ClienteApi → API**.

- La Vista no importa `package:http` ni servicios; solo escucha a su VistaModelo y la llama.
- La VistaModelo extiende `ChangeNotifier`, recibe sus repositorios por constructor y expone estado
  inmutable hacia afuera (getters) y acciones (métodos). Llama a `notifyListeners()` al cambiar el estado.
- Los repositorios devuelven modelos de `datos/modelos/`, nunca `Map` ni JSON crudo.
- La app **no se conecta a la base de datos** ni guarda credenciales de ella: solo conoce la URL de la API.
- Las funcionalidades no se importan entre sí; lo que compartan va a `datos/` o `compartido/`.

## Archivos únicos (no duplicar valores fuera de ellos)

| Qué | Archivo | Uso |
|---|---|---|
| Colores | `lib/nucleo/tema/colores.dart` | `ColoresApp.primario` |
| Iconos (Font Awesome) | `lib/nucleo/iconos.dart` | `FaIcon(IconosApp.catalogo)` |
| Tipografía (Roboto) | `lib/nucleo/tema/tipografia.dart` | `Theme.of(context).textTheme.titleMedium` |
| Espacios, radios, tamaños | `lib/nucleo/tema/dimensiones.dart` | `Dimensiones.espacioM` |
| Estilo de componentes Material | `lib/nucleo/tema/tema.dart` | heredado por los widgets |
| Textos fijos | `lib/nucleo/textos.dart` | `TextosApp.misEventos` |
| Rutas | `lib/nucleo/rutas.dart` | `context.go(Rutas.inicio)` |
| Servidor / entorno | `config/entornos/*.json` → `lib/nucleo/config/configuracion.dart` | `Configuracion.urlServidor` |

- Fuera de `lib/nucleo/` está prohibido: `Color(0x…)`, `Colors.`, `Icons.`, `CupertinoIcons.`,
  `FontAwesomeIcons.`, `fontSize:`, `fontFamily:`. Lo vigila `test/reglas/estilos_centralizados_test.dart`.
- Nombra colores e iconos por su función (`error`, `escanearQr`), no por su aspecto (`rojo`, `qrcode`).
- Si falta un color, icono, texto o medida, agrégalo al archivo central y úsalo desde ahí.
- Un widget nuevo que se use en 2+ funcionalidades va a `compartido/widgets/`.

## Convenciones

- Código, comentarios y textos en **español**. Archivos `snake_case.dart`, clases `PascalCase`.
- Pantallas `pagina_*.dart` / `Pagina*`; VistaModelo `*_vm.dart` / `*Vm`; `repositorio_*` / `Repositorio*`;
  `servicio_*` / `Servicio*`; constantes centrales en clases `abstract final`.
- Imports del proyecto con ruta relativa dentro de `lib/`; en `test/` con `package:app/...`.
- Usa `const` siempre que se pueda. Comillas simples. Respeta `analysis_options.yaml`.
- Un widget por archivo, salvo widgets privados (`_Nombre`) pequeños que solo usa ese archivo.
- Comenta el **porqué** (regla de negocio, RF, decisión), no lo obvio. Cita el RF cuando aplique (`// RF-37`).

## Pruebas

- **La prueba se escribe antes que el código** y se muestra fallando (ver `/pareja`).
- Las pruebas automáticas nunca llaman al servidor real: repositorios falsos o `MockClient`.
- `test/` replica la estructura de `lib/`.
- Toda VistaModelo nueva lleva pruebas con un repositorio falso (sin red).
- Todo servicio/repositorio que lea JSON lleva pruebas de conversión con respuestas de ejemplo del backend.
- Toda pantalla nueva lleva al menos una prueba de widget que la dibuje con `TemaApp.claro`.

## API y backend

- Fuente de verdad: el backend (`routes/api.php` y sus controladores en `/home/jtorres/ECUISHARE/Web/ecuishare-web3`). No hay documento de contrato; cada endpoint se verifica contra el
  controlador al tomar su historia. Si no existe (404/405/501/503), la app muestra "no disponible" y no se rompe.
- Base `/api/v1`, `Authorization: Bearer <token>`, errores `{"error":{"codigo","mensaje","detalles"}}`
  o validaciones de Laravel (`errors`). Escrituras con `Idempotency-Key`.
- RF-04: el login muestra siempre el mismo mensaje para correo inexistente o contraseña errónea.
- Tokens solo en almacenamiento cifrado del dispositivo (RF-09). Nunca en `SharedPreferences` ni en logs.
- El backend y la web viven en otro repositorio (`/home/jtorres/ECUISHARE/Web/ecuishare-web3`).
  El desarrollador y Claude pueden modificarlo (API y web del Encargado de Área). Al trabajar allí rige
  su propio `CLAUDE.md`, y siguen valiendo "haz solo el paso que se pide" y "git lo ejecuta el desarrollador".

## Seguridad y entornos

- `config/entornos/*.json` solo lleva URLs y etiquetas; nunca contraseñas, tokens ni llaves.
  Pruebas personales en `*.privado.json` (ignorado por git).
- No subir llaves (`*.jks`, `key.properties`, `.env`) ni respaldos de BD.
- HTTP sin cifrar solo en compilaciones debug/profile; release exige HTTPS (RNF-03).

## Git (lo ejecuta el desarrollador)

- `main` = producción (protegida, solo por pull request). `pruebas` = integración (rama por defecto).
  Trabajo en `feature/<descripcion>` o `fix/<descripcion>`, que nacen de `pruebas`.
- Detalle del flujo en `docs/005-FLUJO-DE-TRABAJO.md`.

## Documentación

- `docs/` guarda copias de las guías de `/home/jtorres/ECUISHARE/Movil/ReadmesMovil`. El original vive allá
  (numerado `NNN-NOMBRE.md` e indexado en `000-Readme.md`); un documento nuevo se crea allá y se copia aquí.
- No pongas en `docs/` respaldos SQL, scripts del VPS ni nada con credenciales.
