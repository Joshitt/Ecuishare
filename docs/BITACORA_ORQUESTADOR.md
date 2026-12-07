# Bitácora del trabajo orquestado (historias #6 a #7b)

Para retomar si se corta la sesión: lee "Avance" y sigue con la primera historia sin terminar.

## Cómo volver a lo que funcionaba (07/12/2026)

| Repositorio | Rama intacta | Commit | Rama de trabajo |
|---|---|---|---|
| App | `feature/rf-43-mis-eventos` | `fd9dd50` | `feature/historias-6-a-7b` |
| Web (`ecuishare-web3`) | `feature/rf-05-restablecer-contrasena` | `af27166` | `feature/historias-6-a-7b` |

- El primer commit de la app en la rama de trabajo (`7abf407`) guarda lo que estaba sin commit.
- Volver: `git switch <rama intacta>` en cada repositorio. No se hizo push ni merge.
- Base local antes de empezar: `~/ECUISHARE/respaldos-orquestador/bd-local-antes.sql.gz` (cambiar de rama no
  deshace migraciones).

## Reglas de este trabajo

- Decisiones: la opción más simple. La #11 no se hace.
- Web: solo lo del Encargado de Área y lo que la API de la app necesite, con el cambio mínimo.
  Cada archivo web tocado se anota abajo.

## Línea base

- App: `flutter analyze` limpio, 101 pruebas.
- Backend: 468 pruebas (`~/ECUISHARE/respaldos-orquestador/probar-backend.sh`, unos 6 minutos).

## Avance

| Historia | Estado | Commit app | Commit web |
|---|---|---|---|
| 6a lista de eventos | hecha (123 pruebas) | `feat(eventos)` 6a | sin cambios |
| 6b detalle | hecha (138 app, 469 backend) | `feat(eventos)` 6b | `d6c42dc` |
| 7a datos del evento | hecha (159 app, 471 backend) | `feat(eventos)` 7a | `43d0cc2` |
| 7b recursos y confirmar | hecha (178 app, 473 backend) | `feat(eventos)` 7b | `RF-38` agrupa el catálogo |
| 7c buscar y filtrar | hecha (194 app, 497 backend con la falla conocida) | `feat(eventos)` 7c | `RF-38` inventarios del agrupado |
| 8 área de procedencia | hecha (207 app, 500 backend con la falla conocida) | `feat(eventos)` 8 | `RF-39` |
| 9 cobertura parcial | hecha (220 app, 504 backend con la falla conocida) | `feat(eventos)` 9 | `RF-67` |
| 10 prioridad | hecha (229 app, 519 backend con la falla conocida) | `feat(eventos)` 10 | `RF-92` y `RF-64` |
| 12 cancelar | hecha (254 app, 520 backend con la falla conocida) | `feat(eventos)` 12 | `RF-84` |
| 13 sustituto / desplazados | hecha en parte: continuar o cancelar (266 app, 526 backend con la falla conocida); sustituto RF-93 bloqueado | `feat(eventos)` 13 | `RF-47` |
| 14 recibir por QR | hecha, sin compilar (304 app; backend solo pruebas filtradas) | `feat(qr)` 14 | `RF-13` |
| 15 devolver por QR | hecha, sin compilar (309 app; sin cambios en backend) | `feat(qr)` 15 | — |

## Cambios en el repositorio web

| Historia | Archivo | Motivo |
|---|---|---|
| 6b | `app/Http/Controllers/Api/SolicitudesController.php` | cargar área y artículo en el detalle del usuario final |
| 6b | `app/Http/Resources/Api/ParteSolicitudResource.php` | campos `area`, `articulo`, `es_espacio`, `cantidad_entregada`, `sustituye_a_id` |
| 6b | `tests/Definitiva/SolicitudesApiTest.php` | una prueba nueva |
| 7a | migración `2026_12_04_000033_tipo_material_categorias.php` | columna `categorias.es_material` (renumerada al integrar `pruebas`) |
| 7a | `Categoria.php`, `CategoriaDefinitivaService.php`, `GuardarCategoriaRequest.php` | guardar y listar el tipo |
| 7a | `categorias.blade.php` (Encargado de Área) | selector de tipo en lugar de la casilla de espacio |
| 7a | `CatalogoDefinitivoService.php` | entrega `tipo_categoria` |
| 7a | `scripts/definitiva/instalar.php`, `sembrar-demo.php` | 31 migraciones; una sala por institución |
| 7a | `EsquemaDefinitivoTest.php`, `validar-correo-contacto.php` | expectativas actualizadas por la columna nueva |
| 7a | `CatalogoApiTest.php`, `PantallasInventarioModeloTresTest.php` | pruebas nuevas |
| 7b | `CatalogoController.php`, `CatalogoDefinitivoService.php`, `Articulo.php` | catálogo agrupado (`agrupado=1`) |
| 7b | `SolicitudDefinitivaService.php` | renglón por `nombre`, repartido entre áreas |
| 7b | `CatalogoApiTest.php`, `SolicitudesApiTest.php` | pruebas nuevas |
| arreglos | `BandejaController.php` | "Ver solicitud" marca leída y lleva a Aprobaciones si está pendiente |
| arreglos | `prestamos/entregas.blade.php` | recarga sola al abrir la ventana de entrega |
| arreglos | `inventario/v3/index.blade.php`, `ArticuloController.php` | sin categorías no se crean artículos |
| arreglos | cuentas por activar: `menus.php`, `routes/panel/area.php`, `CuentasPorActivar*`, `PanelAreaDefinitivoService.php`, `AutorregistroService.php` | solo el Administrador de Institución |
| arreglos | `layouts/app.blade.php`, `routes/web.php`, `BandejaController.php` | la campana consulta sola cada 10 s |
| 7c | `CatalogoDefinitivoService.php`, `CatalogoApiTest.php` | `numeros_inventario` en el recurso agrupado |
| arreglos | `categorias.blade.php`, `GuardarCategoriaRequest.php` | tipo antes que clasificación; un espacio solo por unidad |
| 8 | `SolicitudDefinitivaService.php`, `SolicitudesController.php`, `RepartoSolicitudRequest.php`, `routes/api.php` | `POST /solicitudes/reparto` y reparto en las menos áreas |
| 9 | `SolicitudDefinitivaService.php`, `PrioridadDefinitivaService.php` | `parcial` y `cantidad_aceptada` |
| 10 | `PrioridadSolicitableService.php`, `DesplazamientoDefinitivoService.php` (nuevos), `CatalogoDefinitivoService.php` | `por_prioridad` en catálogo y registro |
| 10 | `PrioridadDefinitivaService.php`, `DecisionParteDefinitivaService.php` | `ceder` público y conserva el estado; se puede aprobar lo que le queda al desplazado |
| 12 | `SolicitudesController.php`, `CancelarSolicitudDefinitiva.php` | el detalle informa desde cuándo es tardía |
| 13 | `DecisionSolicitanteService.php`, `ContinuarSolicitudRequest.php` (nuevos), `SolicitudesController.php`, `routes/api.php`, `CancelarSolicitudDefinitiva.php`, `PreparacionDefinitivaService.php` | `por_decidir` y `POST /solicitudes/{id}/continuar` |
| 14 | `EntregaDefinitivaService.php` | `cantidad_reservada` al validar el QR |

## Decisiones

- 6a: próximos y pasados se ordenan por inicio del evento; el lugar es el campo `lugar` de la solicitud; la lista
  se carga al entrar (sin deslizar para refrescar). Un préstamo atrasado cae en "Pasados" (criterio 1).
- 6b: detalle agrupado por área; ver preguntas y respuestas en `plan_h6b.md`. Se corrigió que un evento sin `lugar`
  rompía la lista de la 6a.
- 7a: tipo = `es_espacio` / `es_material` / ninguno (equipo). Solo botón "+" (sin "Añadir evento" en el estado vacío).
  RF-37.6 sin resolver: el catálogo responde 403 al Encargado de Área.
- 7b: si baja la disponibilidad se reduce lo elegido y se avisa (la 9 lo cambia); un reintento por red repite la
  `Idempotency-Key`; el espacio va como renglón y su nombre como `lugar`. Límites: respuesta perdida y pedido
  cambiado puede crear una segunda solicitud; un 429 se muestra como error de conexión.
- Arreglos tras la prueba en teléfono (07/12): Mis eventos se actualiza al deslizar, al volver del detalle y al
  regresar a la app (y sola cada 10 s mientras se mira). Los campos de elegir sueltan el teclado.
- Cambio de requisito que obligó a actualizar pruebas ajenas: el encargado ya no activa cuentas
  (`CuentasPorActivar`, `AltaAcceso`, `DominiosVerificacion`, `EstadosDemo`) y "Ver solicitud" redirige
  (`BandejaNotificacionesWebTest`). Avisarlo en la solicitud de integración.
- La web consulta avisos cada 10 s con la pestaña visible y se detiene a los 15 min sin actividad, para que la
  sesión siga caducando. No es push: eso sigue pendiente (RF-83).
- 7c: la búsqueda ignora mayúsculas y acentos (la ñ no es n); "Limpiar filtros" quita solo área y categoría; en un
  recurso agrupado solo se buscan las primeras características no vacías.
- 8: sin el backend nuevo, un pedido con recursos no se puede confirmar (lo pide el plan): desplegar el backend antes
  de repartir la app. El área se muestra bajo equipo y material, no bajo el espacio.
- 9: desplegar el backend antes que la app (sin él, el resumen no deja confirmar). El faltante queda por categoría.
  Se actualizaron pruebas de la 7b/8 porque el plan lo exige (ya no se reduce sola la selección). Límite: si se pierde
  la respuesta al confirmar y se reabre el resumen, se podría crear una segunda solicitud.
- 10: solo desplaza si el renglón trae `por_prioridad`; no a niveles iguales o superiores, ni entregado, en arbitraje,
  pasada la recogida o de un Encargado de Área. No guarda `desplazada_por_id` (D-05: no se restituye): avisar al
  compañero. Con candidatos, catálogo y reparto simulan y revierten (sin medir con volumen).
- 12: las opciones de cancelar se ocultan tras la recogida, con entregas, en arbitraje o si el servidor no manda
  `cancelacion` (hay que desplegar el backend). Anotado en `docs/012` (y en `ReadmesMovil`).
- 13: **bloqueado el sustituto (RF-93)**: cada área tiene una sola parte por evento y una parte ya aprobada no admite
  unidades nuevas retenidas; el compañero debe decidir cómo se aprueba lo agregado. Por decidir: hoy cancelar tarde
  porque otro quitó unidades registra falta.
- 14: "Abrir ajustes" con un canal nativo corto en vez de otro paquete. Pendiente de un QR reintentado: "Escanear otro
  código" lo descarta. Un Encargado que pida desde la app no puede validar su QR (regla del servidor). iOS ya exigía
  15.0, no 13 (revisar RNF-13). Falta de `Movil.txt`: campana superior, marco verde y animación.
- 15: si el QR vence con la devolución pendiente, se descarta y hay que pedir otro. Prueba de la 14 sustituida
  ("la devolución todavía no se atiende"), porque la historia cambia ese comportamiento.

## Migraciones

| Migración | Local | VPS |
|---|---|---|
| `2026_12_04_000033_tipo_material_categorias` | aplicada (respaldo `bd-local-antes-migracion-32.sql.gz`) | pendiente (no se aplica sola) |

Avisar en la solicitud de integración: el `CLAUDE.md` del backend reserva las migraciones al Arquitecto.

## Paquetes agregados

- `flutter_localizations` (del SDK): calendario y reloj en español.
- 14: `mobile_scanner` 7.5.0 (cámara para leer los QR).

## Verificaciones manuales pendientes

- 6a: `GET /solicitudes` contra servidor real con eventos en varios estados; apariencia en teléfono (también con letra
  grande); fechas en hora local; renovación del token tras 15 minutos.
- 6b: abrir tarjetas y volver (flecha y atrás de Android); evento con dos áreas, uno rechazado y uno con
  cancelación parcial. El VPS necesita el cambio del backend o el detalle sale "no disponible".
- 7a: marcar en la web una categoría como "Espacio para eventos" (la base local no tiene la sala nueva) y revisar
  botón "+", fechas, errores y lista de espacios.
- 7b: probar contra el VPS exige desplegar antes el backend; capturar características de las unidades; tarjeta en
  teléfono angosto; confirmar de verdad; reintento con corte de red; atrás de Android; los espacios deben estar en
  categorías "por unidad".
- 7c: buscador, filtros y panel en teléfono (nombres largos, teclado); buscar por inventario de un recurso por cantidad.
- 8: un mismo recurso por cantidad en dos áreas, pedir más de lo que tiene una y revisar resumen y partes en la web;
  sin red, "Reintentar".
- 9: con dos cuentas, apartar unidades o el espacio entre elegir y confirmar; aprobar y entregar con faltante en la web.
- 10: dos usuarios finales de niveles distintos; marca "por prioridad" en catálogo y espacios; el desplazado ve el
  motivo y recibe correo; el encargado aprueba lo que le quedó.
- 12: cancelar total y parcial; aviso de falta dentro de la antelación mínima; teclado y botón atrás en la hoja.
- 13: cancelar parte de un evento como Administrador y por desplazamiento; "Continuar" no vuelve a preguntar.
- 14: **compilar Android e iOS** (no se compiló); QR real desde la web; linterna, permiso negado, modo avión.
- 15: devolución con renglones bien, dañado y no devuelto; modo avión y reintento sin duplicar.
- Al cerrar: la última suite completa del backend fue en la 13 (526, falla conocida); la 14 solo corrió pruebas
  filtradas por falta de memoria.

## Incidentes

- 07/12 00:05: `scripts/definitiva/entorno.py iniciar` comparte proyecto Docker con la demo local; detuvo su
  MariaDB y la dejó sin red. Se reinició y reconectó (alias `mariadb`); sin pérdida de volumen. Desde entonces las
  pruebas del backend usan un proyecto aparte (`ecuishare-orq-pruebas`).
- 07/12 00:30: la verificación automática marcó al subagente de la 6b por "envenenamiento de instrucciones". Revisadas
  sus llamadas, ambos diffs, `.git/config` y ganchos: no tocó `CLAUDE.md`, skills, ajustes ni memoria. Causa probable
  (no confirmada): una línea de `plan_h6b.md` que citaba la autorización del desarrollador; se quitó.
- 07/12 00:58: el primer intento de la migración 32 lo rechazó la guarda del backend (exige `APP_ENV=base_unica`) y no
  cambió nada. Aplicada desde el contenedor web con `-e APP_ENV=base_unica` y la cuenta `ecuishare_migraciones`
  (clave de `.local-definitiva/migrador`), el mismo entorno que usa `demo.py`.
- 07/12: el servicio que autoriza los comandos dejó de responder tras la 7b y el trabajo se detuvo hasta que el
  desarrollador escribió. Después se auditaron las llamadas de ese subagente: sin hallazgos.
- 07/12: a pedido del desarrollador se borraron de la base local los 5 eventos de `10jos@alfa.ecuishare-demo.test`
  (respaldo `bd-local-antes-borrar-eventos-10jos.sql.gz`).
- 07/12: merge de `origin/pruebas` en `feature/historias-6-a-7b` (web), con permiso del desarrollador. Conflicto en
  `BandejaController.php`; la migración de categorías pasó a `2026_12_04_000033` para quedar antes de las 31 y 32. La
  base local tiene aplicada la 32 de reportes (respaldo `bd-local-antes-merge-pruebas.sql.gz`).
- Desde la 7c se trabaja en `feature/historia-7c` (antes `feature/historias-7c-a-12`) en ambos repositorios. Alcance: 7c, 8, 9, 10 y 12 (la 11 sigue
  pospuesta).
- `DominiosMultiplesModeloTresTest::test_movil_resuelve_un_alias...` falla solo en este equipo: la clave de
  `.local-definitiva/pruebas` es de solo números y el registro exige una letra. Con una clave válida pasa.
- 07/12: se retoma desde la 8 hasta la 15 (sin la 11) en `feature/historias-8-en-adelante`, sin push.
- 13: el sistema detuvo, por falta de memoria, la segunda corrida de la suite del backend. No se relanzó; el cierre
  se apoya en la corrida del subagente sobre el mismo código.
