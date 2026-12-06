# Especificación de Requerimientos de Software

**Proyecto** Ecuishare
**Código** `ECUISHARE-ERS-001`
**Versión** 2.0
**Estado** Aprobado
**Fecha** 3 de noviembre de 2026

**Equipo**
Josue Joel Ortiz Torres — Jefe de Proyecto
Alejandro Alonso Bernal Hernandez — Arquitecto de Software
Aldo Alberto Mancilla Martinez — Analista de Sistemas
Josue Joel Ortiz Torres — Gestor de Configuración y Calidad

**Cliente** Mauro Sánchez Sánchez

---

## Quiénes elaboraron este documento

Los responsables de este documento se registran en la Tabla 1.

*Tabla 1. Elaboradores del documento*

| Rol | Nombre | Responsabilidad en este documento | Fecha | Firma |
|---|---|---|---|---|
| Elaboró | Josue Joel Ortiz Torres | Redacción de la especificación | 03/11/2026 | — |
| Revisó | Por asignar | Verificación de completitud y coherencia | — | — |
| Revisó | Alejandro Alonso Bernal Hernandez | Verificación de aplicabilidad técnica | — | — |
| Aprobó | Josue Joel Ortiz Torres (Jefe de Proyecto) | Autorización y liberación de la versión | 03/11/2026 | — |
| Validó | Mauro Sánchez Sánchez | Conformidad del cliente | — | — |

## Historial de cambios

Los cambios de este documento se registran en la Tabla 2.

*Tabla 2. Historial de cambios*

| Versión | Fecha | Autor | Descripción del cambio | Aprobó |
|---|---|---|---|---|
| 2.0 | 03/11/2026 | Josue Joel Ortiz Torres | Aprobación. Cambio mayor respecto a la versión 1.0 por alterar decisiones, alcance y reglas ya establecidas (Manual de Calidad, Tabla 19). Quedan tomadas las decisiones DEC-22 a DEC-40 (Anexo A). Sin cambios de requerimientos respecto a la versión 1.1. | Josue Joel Ortiz Torres |
| 1.1 | 03/11/2026 | Josue Joel Ortiz Torres | Incorporación de los hallazgos de la auditoría de la versión 1.0 y de sus resoluciones (DEC-22 a DEC-40, Anexo A). Cambio de nombre a Ecuishare y de códigos a `ECUISHARE-*`. Nuevos RF-84 a RF-102. Eliminación de RF-65, RF-66 y RNF-16. Desplazamiento jerárquico automático en lugar del arbitraje. Modelo de estados que separa el estado operativo del artículo de su ocupación por intervalo. Límites de paquete: artículos, cuentas de Encargado y almacenamiento. Conservación de datos, renovación automática y borrado tras impago. Origen de cada requerimiento corregido, sección 6.2 completa, conteos recalculados, tablas tituladas. Las prioridades de los RF nuevos son propuestas y se validan con el cliente. | — |
| 1.0 | 27/09/2026 | No registrado | Línea base para el hito LCO. Sin firmas; fechada antes de la aprobación del Manual de Calidad | No registrado |
| 0.1 | 21/09/2026 | No registrado | Creación del documento | — |

---

## Contenido

1. Introducción
2. Descripción general
3. Requerimientos funcionales
4. Requerimientos no funcionales
5. Reglas de negocio
6. Matriz de trazabilidad
7. Aprobación de la línea base
Anexo A. Decisiones por registrar en la Bitácora de Decisiones
Anexo B. Pendientes de confirmación

## Índice de tablas

| Tabla | Título |
|---|---|
| 1 | Elaboradores del documento |
| 2 | Historial de cambios |
| 3 | Definiciones |
| 4 | Referencias |
| 5 | Actores del sistema |
| 6 | Restricciones generales |
| 7 | Estados operativos del artículo |
| 8 | Estados de la solicitud |
| 9 | Módulos funcionales |
| 10 | Requerimientos del módulo M1 |
| 11 | Requerimientos del módulo M2 |
| 12 | Requerimientos del módulo M3 |
| 13 | Requerimientos del módulo M4 |
| 14 | Requerimientos del módulo M5 |
| 15 | Requerimientos del módulo M6 |
| 16 | Requerimientos del módulo M7 |
| 17 | Requerimientos del módulo M8 |
| 18 | Requerimientos del módulo M9 |
| 19 | Requerimientos del módulo M10 |
| 20 | Parámetros configurables y valores de fábrica |
| 21 | Requerimientos del módulo M11 |
| 22 | Requerimientos del módulo M12 |
| 23 | Requerimientos de seguridad y privacidad |
| 24 | Requerimientos de rendimiento y eficiencia |
| 25 | Requerimientos de disponibilidad y continuidad |
| 26 | Requerimientos de compatibilidad y usabilidad |
| 27 | Requerimientos de mantenibilidad y portabilidad |
| 28 | Reglas de negocio |
| 29 | Trazabilidad entrevista → requerimientos |
| 30 | Decisiones que se apartan de lo expresado por el cliente |
| 31 | Conteo de requerimientos |
| 32 | Firmas de aprobación de la línea base |
| 33 | Decisiones por registrar |
| 34 | Pendientes de confirmación |

---

# 1. Introducción

## 1.1 Propósito

Especificar de forma completa, verificable y auditable el comportamiento requerido de la plataforma Ecuishare, de modo que sirva como base contractual entre el equipo de desarrollo y el cliente, y como referencia única para el diseño, la construcción y las pruebas.

## 1.2 Alcance del producto

Ecuishare es una plataforma de software como servicio (SaaS), de arquitectura multi-inquilino, que se renta a instituciones de cualquier ámbito (educativas, empresariales u otras) para gestionar el préstamo interno de equipo y espacios destinados a eventos. Comprende dos interfaces: una plataforma web administrativa y una aplicación móvil.

## 1.3 Definiciones

Los términos de este documento se usan con el significado de la Tabla 3.

*Tabla 3. Definiciones*

| Término | Definición |
|---|---|
| **Institución** | Organización cliente que contrata el servicio. Cada una opera sobre su propia base de datos. |
| **Área** | Unidad organizativa dentro de una institución que resguarda equipo o espacios y los presta (por ejemplo: Sistemas, Control Escolar, Cultura). |
| **Artículo** | Unidad individual prestable, identificada de forma unívoca. Incluye equipo y **espacios físicos**. |
| **Categoría** | Agrupación de artículos. Se clasifica en *homogénea* o *diferenciada*. |
| **Categoría homogénea** | Aquella cuyas unidades son intercambiables (mesas, sillas, cables). El solicitante pide cantidad y el sistema asigna unidades. |
| **Categoría diferenciada** | Aquella cuyas unidades no son intercambiables (proyectores, cómputo, espacios). El solicitante elige la unidad concreta. |
| **Estado operativo** | Condición de un artículo que determina si puede prestarse: `Disponible`, `En Mantenimiento`, `Fuera de servicio` o `Baja Definitiva` (Tabla 7). |
| **Ocupación** | Compromiso de una unidad durante un intervalo: `Retenida`, `Reservada` o `En préstamo`. Una unidad puede tener varias ocupaciones en intervalos que no se traslapen. |
| **Evento** | Actividad que motiva una solicitud de préstamo, con fecha y horario, lugar, objetivo, materiales requeridos y fechas de recogida y de devolución. |
| **Solicitud** | Petición de préstamo asociada a un evento. |
| **Solicitante** | Usuario Final o Encargado de Área que crea una solicitud. |
| **Retención** | Ocupación provisional de unidades, en espera de la aprobación del Encargado de Área. |
| **Reserva** | Ocupación en firme de una unidad para un intervalo, una vez aprobada la solicitud. |
| **Préstamo** | Ocupación que inicia con la entrega física documentada y concluye con la devolución documentada. |
| **Nivel de jerarquía** | Posición numérica de un usuario dentro de su institución, derivada del patrón de su correo electrónico; 1 es el nivel más alto. |
| **Tipo de usuario** | Etiqueta legible asociada a cada patrón de correo (por ejemplo: Profesor, Alumno, Director). |
| **Desplazamiento jerárquico** | Liberación automática de la ocupación de un usuario de menor nivel cuando uno de mayor nivel solicita la misma unidad en un intervalo traslapado. |
| **Falta** | Incumplimiento registrado a nombre de un solicitante: entrega tardía, *no-show* o cancelación tardía. |
| ***No-show*** | Reserva confirmada que nunca fue recogida por el solicitante. |
| **Plazo de gracia** | Periodo de 30 días en solo lectura que sigue al vencimiento de un contrato sin pago. |
| **Inquilino** (*tenant*) | Cada institución cliente, con su base de datos independiente. |

## 1.4 Referencias

Los documentos relacionados se listan en la Tabla 4.

*Tabla 4. Referencias*

| Documento | Código o archivo | Situación |
|---|---|---|
| Transcripción de la entrevista con el cliente | `entrevistaMauro.txt` | Fuente primaria. Las referencias L## son números de línea |
| Minuta de Entrevista de Levantamiento | `ECUISHARE-MIN-001` | Por elaborar (Anexo B, D-12) |
| Bitácora de Decisiones | `ECUISHARE-BIT-001` | Por elaborar; debe registrar las decisiones del Anexo A |
| Acta de Inicio del Proyecto | `ECUISHARE-ACT-001` | — |
| Manual de Calidad | `ECUISHARE-MAN-CAL` v1.2 | Vigente |
| Manual de Desarrollo | `ECUISHARE-MAN-DES` | Contiene el procedimiento de Solicitud de Cambio |
| Manual de Base de Datos | `ECUISHARE-MAN-BDD` | — |
| Manual de Programación | `ECUISHARE-MAN-PRG` | — |
| Auditoría de la ERS 1.0 y sus resoluciones | `AUDITORIA-ERS.md`, `RESOLUCIONES-AUDITORIA.md` | Origen de los cambios de esta versión |

---

# 2. Descripción general

## 2.1 Perspectiva del producto

Ecuishare es un producto nuevo, sin sistemas antecesores ni necesidad de migración de datos. Se comercializa bajo suscripción y cada institución cliente opera de forma aislada.

## 2.2 Actores del sistema

Los actores se describen en la Tabla 5.

*Tabla 5. Actores del sistema*

| Actor | Interfaz | Descripción |
|---|---|---|
| **Administrador General** | Web | Propietario de la plataforma. Administra paquetes, instituciones, contratos y pagos. Es único para todo el sistema. |
| **Administrador de Institución** | Web | Responsable de una institución cliente. Contrata y cambia de paquete, configura áreas y categorías, da de alta encargados, define patrones de correo, niveles y tipos de usuario, asigna el área de adscripción de los usuarios, configura parámetros, consulta inventario, eventos, préstamos y reportes de todas las áreas, y cancela solicitudes. No presta equipo. |
| **Encargado de Área** | Web y móvil | En la web: registra el inventario de su área, aprueba o rechaza solicitudes, ejecuta la entrega y la devolución, y cancela solicitudes que afecten a su área. En el móvil: crea solicitudes como solicitante. |
| **Usuario Final** | Móvil | Miembro de la institución que solicita préstamos y recibe y devuelve equipo o espacios mediante código de respuesta rápida (QR). |
| **Sistema de correo** | — | Actor externo que entrega las notificaciones formales. |
| **Servicio de notificación *push*** | — | Actor externo que entrega los avisos inmediatos a la aplicación móvil. |
| **Pasarela de pago** | — | Actor externo, en entorno de pruebas, que procesa el cobro de las suscripciones, sus cambios y sus renovaciones. |

## 2.3 Jerarquía de niveles

Cada institución configura patrones de correo, y a cada uno le asocia un nivel numérico (1 es el más alto) y un tipo de usuario. Ejemplos: `@director.empresa.com` → nivel 1, Director; `@empleado.empresa.com` → nivel 3, Empleado; `@alumno.universidad.mx` → nivel 4, Alumno. El nivel y el tipo se asignan automáticamente al registrarse y solo el Administrador de Institución puede corregirlos. Cuando un usuario de mayor nivel solicita una unidad ocupada por uno de menor nivel, se aplica el desplazamiento jerárquico (RN-16).

## 2.4 Restricciones generales

Las restricciones se listan en la Tabla 6.

*Tabla 6. Restricciones generales*

| # | Restricción |
|---|---|
| C-01 | El Usuario Final opera **exclusivamente** desde la aplicación móvil. La creación de solicitudes y el escaneo de los QR de entrega y devolución se realizan exclusivamente desde la aplicación móvil, también cuando el solicitante es un Encargado de Área. |
| C-02 | Cada institución dispone de una **base de datos independiente**. Ninguna consulta cruza datos entre instituciones. |
| C-03 | El manejador de base de datos es MariaDB. |
| C-04 | El *backend* se construye con Laravel 12 sobre PHP 8.3; las interfaces web y móvil, con Flutter. **Riesgo registrado:** el soporte de seguridad de Laravel 12 termina en febrero de 2027; su actualización posterior se tramita por Solicitud de Cambio. |
| C-05 | El procesamiento de pagos opera contra el **entorno de pruebas** de la pasarela. |
| C-06 | La identidad visual del producto es única y no se personaliza por institución. |
| C-07 | La autenticación es local en la versión 1. La integración con directorios institucionales se difiere porque el producto se ofrece también a instituciones no educativas (DEC-26). |

## 2.5 Supuestos y dependencias

1. Cada institución cliente segmenta sus correos electrónicos por subdominio o por patrón identificable, o bien acepta la asignación manual de niveles.
2. El equipo prestable cuenta con número de inventario o número de serie previo a su registro. Los espacios se identifican con una clave interna que captura el Encargado de Área.
3. Los solicitantes disponen de un dispositivo móvil con cámara funcional.
4. La institución cuenta con conectividad en los puntos de entrega y devolución de equipo.

## 2.6 Modelo de estados

Un artículo tiene un **estado operativo**, que determina si puede prestarse, y cero o más **ocupaciones** por intervalo, que determinan cuándo está comprometido. Ambos conceptos son independientes: un proyector `Disponible` puede estar `Reservado` el jueves y libre el viernes. Los estados operativos se definen en la Tabla 7.

*Tabla 7. Estados operativos del artículo*

| Estado | Significado | Quién lo asigna |
|---|---|---|
| `Disponible` | Se puede prestar | Encargado de Área (RF-35); automático tras devolución sin incidencia (RF-21) |
| `En Mantenimiento` | En reparación; no se presta | Encargado de Área (RF-35); automático por daño (RF-70) |
| `Fuera de servicio` | La institución lo tiene, pero no lo presta | Encargado de Área (RF-35) |
| `Baja Definitiva` | Ya no forma parte del inventario prestable | Encargado de Área (RF-35) |

Las ocupaciones posibles son `Retenida` (RF-59), `Reservada` (RF-40) y `En préstamo` (RF-15). Una ocupación se libera por rechazo, expiración, cancelación, desplazamiento jerárquico, *no-show* o devolución. Los estados de una solicitud se definen en la Tabla 8.

*Tabla 8. Estados de la solicitud*

| Estado | Significado |
|---|---|
| `Pendiente de aprobación` | Unidades retenidas, en espera del Encargado de Área (RF-59) |
| `Reservada` | Aprobada; unidades reservadas (RF-40) |
| `En préstamo` | Al menos una unidad entregada y no devuelta (RF-14) |
| `Devuelta` | Todas las unidades entregadas fueron devueltas (RF-17) |
| `Cancelada` | Cancelada por el solicitante, por otro rol o por desplazamiento jerárquico (RF-84, RF-46, RF-92) |
| `Rechazada` | Rechazada por el Encargado de Área (RF-61) |
| `Expirada` | Venció el plazo de aprobación (RF-62) |
| `No recogida` | Se declaró *no-show* (RF-73) |

El estado de una solicitud fragmentada entre áreas con resultados distintos queda pendiente (Anexo B, D-07).

## 2.7 Módulos del sistema

Los módulos y los requerimientos que agrupan se listan en la Tabla 9. RF-65 y RF-66 se eliminaron en la versión 1.1.

*Tabla 9. Módulos funcionales*

| Clave | Módulo | Requerimientos |
|---|---|---|
| M1 | Autenticación, registro y perfiles | RF-01 a RF-09, RF-44, RF-45, RF-55 a RF-58, RF-85 |
| M2 | Gestión de paquetes de suscripción | RF-22 a RF-25, RF-54 |
| M3 | Gestión de instituciones, contratos y pagos | RF-26 a RF-29, RF-50 a RF-53, RF-86 a RF-89 |
| M4 | Gestión de áreas y responsables | RF-30 a RF-32 |
| M5 | Gestión de inventario | RF-33 a RF-36, RF-68, RF-90, RF-98 |
| M6 | Solicitudes y eventos | RF-37 a RF-43, RF-59, RF-67 |
| M7 | Aprobación, cancelación y prioridad | RF-46 a RF-48, RF-60 a RF-64, RF-84, RF-92, RF-93, RF-99 |
| M8 | Entrega de equipo | RF-10 a RF-15, RF-94 |
| M9 | Devolución de equipo e incidencias | RF-16 a RF-21, RF-69 a RF-73, RF-95, RF-100, RF-102 |
| M10 | Parámetros de institución | RF-74 |
| M11 | Reportes | RF-75 a RF-81, RF-101 |
| M12 | Notificaciones y mensajería | RF-49, RF-82, RF-83, RF-91, RF-96, RF-97 |

---

# 3. Requerimientos funcionales

> **Convención de prioridad:** **A** = indispensable para la operación · **M** = necesario, con alternativa temporal · **B** = deseable.
> **Convención de origen:** `ENT` = entrevista con el cliente · `DEC-NN` = decisión por registrar en `ECUISHARE-BIT-001` (Anexo A) · `DER` = derivado por análisis.

## 3.1 Módulo M1 — Autenticación, registro y perfiles

Los requerimientos de este módulo se detallan en la Tabla 10.

*Tabla 10. Requerimientos del módulo M1*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-01** | El sistema debe proporcionar una interfaz de inicio de sesión accesible desde la plataforma web y desde la aplicación móvil. | 1. La pantalla solicita correo institucional y contraseña. 2. Está disponible en ambas plataformas. 3. Ofrece acceso a la recuperación de contraseña. | A | DER |
| **RF-02** | El sistema debe autenticar a los usuarios mediante correo electrónico institucional y contraseña. | 1. Con credenciales válidas se concede el acceso. 2. Con credenciales inválidas se deniega. 3. Se verifica que el correo corresponda a un patrón autorizado (RN-04). | A | ENT |
| **RF-03** | El sistema debe generar un *token* de sesión con tiempo de expiración tras una autenticación exitosa. | 1. El *token* se genera solo tras la autenticación exitosa (RF-02). 2. El *token* tiene expiración declarada. 3. Todo *token* queda asociado al usuario y a la institución. | A | DER |
| **RF-04** | El sistema debe denegar el acceso mostrando un mensaje genérico cuando el correo no exista o la contraseña no coincida. | 1. El mensaje es idéntico en ambos casos. 2. No revela si el correo existe. 3. Tras 5 intentos fallidos se bloquea el acceso por 15 minutos. | A | DER |
| **RF-05** | El sistema debe permitir restablecer la contraseña mediante un enlace seguro con expiración enviado al correo institucional. | 1. El enlace expira a los 15 minutos. 2. Es de un solo uso. 3. La nueva contraseña cumple la política de complejidad. 4. Se invalidan las sesiones activas del usuario. | A | DER |
| **RF-06** | El sistema debe dirigir al usuario autenticado al panel correspondiente a su rol. | 1. Cada uno de los cuatro roles llega a su panel. 2. El usuario no puede acceder a paneles de otros roles por URL directa. 3. En la aplicación móvil, el Encargado de Área accede a las funciones de solicitante (RF-37). | A | DER |
| **RF-07** | El sistema debe permitir al Usuario Final consultar su perfil en la aplicación móvil, mostrando nombre completo, área, correo institucional y nivel de jerarquía. | 1. Se muestran los cuatro datos. 2. El usuario puede editar únicamente su teléfono de contacto. 3. No puede modificar su nivel de jerarquía ni su área de adscripción. | A | ENT · DEC-27 |
| **RF-08** | El sistema debe permitir al usuario cerrar su sesión de forma segura, invalidando el *token* en el servidor. | 1. Tras el cierre, el *token* deja de ser válido. 2. Un intento posterior con ese *token* responde con código 401. | A | DER |
| **RF-09** | El sistema debe aplicar una política de sesión diferenciada por plataforma. | 1. En web, 30 minutos sin actividad cierran la sesión, con aviso previo de 2 minutos. 2. En móvil, la sesión persiste entre aperturas de la aplicación mediante un *token* de refresco con vigencia de 30 días. 3. El *token* de refresco se resguarda en el almacén cifrado del dispositivo. | A | DEC-06 |
| **RF-44** | El sistema debe permitir al Administrador de Institución realizar el pre-registro de Encargados de Área. | 1. El formulario solicita únicamente nombre, área asignada y correo institucional. 2. Se valida que el correo cumpla un patrón autorizado. 3. Se genera y envía un enlace con *token* de un solo uso. | A | ENT |
| **RF-45** | El sistema debe permitir al Encargado de Área completar su perfil accediendo mediante el enlace de invitación. | 1. Se valida la vigencia del *token*. 2. Se solicita contraseña segura y teléfono de contacto. 3. Consumido el *token*, el enlace deja de funcionar. 4. La cuenta queda activa al completarse el registro. | A | ENT |
| **RF-55** | El sistema debe permitir al Administrador de Institución configurar los patrones de correo autorizados, asociando a cada uno un nivel de jerarquía y un tipo de usuario. | 1. Se capturan ternas `patrón → nivel → tipo de usuario`. 2. El nivel es un entero donde 1 es el más alto. 3. El tipo de usuario es una etiqueta de texto obligatoria. 4. Se admiten patrones con comodín de subdominio. 5. Debe existir al menos un patrón configurado para que los usuarios puedan registrarse. | A | ENT · DEC-06 · DEC-31 |
| **RF-56** | El sistema debe permitir al Usuario Final autorregistrarse desde la aplicación móvil. | 1. Se solicita nombre completo, correo y contraseña; el área de adscripción **no** se captura (RF-85). 2. Se rechaza el registro si el correo no cumple ningún patrón autorizado (RN-04). 3. Se envía correo de verificación; la cuenta permanece inactiva hasta verificarse. 4. El nivel y el tipo de usuario se asignan automáticamente según el patrón coincidente. | A | ENT · DEC-18 · DEC-27 |
| **RF-57** | El sistema debe permitir al Administrador de Institución modificar manualmente el nivel de jerarquía asignado a un usuario. | 1. El cambio queda registrado en la bitácora de auditoría con autor, fecha y valores anterior y posterior. 2. Se exige capturar un motivo. 3. El cambio surte efecto en la siguiente solicitud del usuario. | A | DEC-06 |
| **RF-58** | El sistema debe generar las credenciales de acceso del Administrador de Institución al activarse su contrato, mediante enlace de establecimiento de contraseña enviado a su correo. | 1. El enlace expira a las 72 horas. 2. Es de un solo uso. 3. Puede reenviarse desde el panel del Administrador General. | A | DER |
| **RF-85** | El sistema debe permitir al Administrador de Institución asignar el área de adscripción de cada Usuario Final. | 1. El área se elige entre las áreas activas de la institución. 2. El Usuario Final no puede capturarla ni modificarla. 3. El cambio queda registrado en la bitácora de auditoría. | A | ENT · DEC-27 |

## 3.2 Módulo M2 — Gestión de paquetes de suscripción

Los requerimientos de este módulo se detallan en la Tabla 11.

*Tabla 11. Requerimientos del módulo M2*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-22** | El sistema debe permitir al Administrador General crear paquetes de suscripción, definiendo nombre, límite de artículos, límite de cuentas de Encargado de Área, límite de almacenamiento de archivos y precio. | 1. Los cinco campos son obligatorios. 2. Los límites son enteros positivos; el de almacenamiento se expresa en megabytes. 3. El precio admite dos decimales. 4. El nombre es único. 5. Los paquetes son **datos configurables**, no valores fijos del sistema. 6. El número de áreas **no** es un límite del paquete. | A | ENT · DEC-21 · DEC-35 |
| **RF-23** | El sistema debe permitir al Administrador General editar las características de un paquete existente. | 1. Las instituciones con ese paquete conservan las condiciones vigentes al momento de su contratación. 2. El cambio aplica solo a contrataciones posteriores. 3. Queda registro del valor anterior. | A | DER |
| **RF-24** | El sistema debe permitir al Administrador General marcar un paquete como inactivo, sin afectar a quienes ya lo tienen contratado. | 1. El paquete inactivo desaparece del catálogo de contratación. 2. Las instituciones que lo tienen siguen operando con normalidad. 3. La operación es reversible. | M | DER |
| **RF-25** | El sistema debe generar un reporte tabular, exportable a valores separados por comas (CSV) y a formato de documento portátil (PDF), con el recuento de instituciones activas agrupadas por paquete contratado. | 1. Agrupa por paquete. 2. Muestra el total por grupo y el gran total. 3. Exporta en ambos formatos. 4. Permite filtrar por rango de fechas. | M | DER |
| **RF-54** | El sistema debe generar un reporte mensual de ventas que muestre los ingresos del periodo, el paquete más contratado y la institución con mayor frecuencia de renovación. | 1. Permite elegir el periodo, incluyendo desde el inicio del mes hasta la fecha de consulta. 2. Muestra los tres indicadores. 3. Exporta a CSV y PDF. | M | DER |

## 3.3 Módulo M3 — Gestión de instituciones, contratos y pagos

Los requerimientos de este módulo se detallan en la Tabla 12.

*Tabla 12. Requerimientos del módulo M3*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-26** | El sistema debe permitir el registro en autoservicio de una institución, capturando nombre comercial, patrón de dominio autorizado y datos de contacto del Administrador de Institución. | 1. El registro es público, sin intervención previa del Administrador General. 2. La institución queda en estado `Pendiente de pago`. 3. Se valida que el dominio no esté registrado por otra institución. | A | ENT · DEC-02 |
| **RF-50** | El sistema debe permitir a la institución en estado `Pendiente de pago` seleccionar un paquete y proceder a su contratación. | 1. Se muestran únicamente los paquetes activos con sus límites y precio. 2. Se elige periodicidad mensual o anual. 3. Se presenta el total antes de confirmar. | A | DEC-02 |
| **RF-51** | El sistema debe procesar el cobro de la suscripción a través de una pasarela de pago operando en entorno de pruebas. | 1. El flujo completo de cobro se ejecuta contra el entorno de pruebas. 2. Un pago rechazado deja a la institución en `Pendiente de pago` con mensaje explicativo. 3. No se procesan cobros con dinero real. | A | DEC-04 |
| **RF-52** | El sistema debe activar automáticamente a la institución al confirmarse el pago, creando su base de datos y su cuenta de Administrador de Institución. | 1. La activación se dispara con la confirmación de la pasarela. 2. Se crea la base de datos del inquilino con su estructura completa. 3. Se envía al administrador el enlace de establecimiento de contraseña (RF-58). 4. El proceso es idempotente ante confirmaciones duplicadas. | A | DEC-02 |
| **RF-53** | El sistema debe notificar automáticamente al Administrador General cada compra, cambio de paquete o renovación de suscripción. | 1. La notificación indica institución, paquete, monto y fecha. 2. Se entrega por correo y en la bandeja interna. 3. Se emite dentro de los 5 minutos posteriores a la confirmación del pago. | M | DER |
| **RF-27** | El sistema debe permitir al Administrador General asignar o cambiar el paquete de una institución, estableciendo fecha de inicio y de expiración del contrato. | 1. Ambas fechas son obligatorias. 2. La de expiración es posterior a la de inicio. 3. Un cambio de paquete a uno con menor cupo se rechaza si la institución ya excede ese cupo. | A | DER |
| **RF-28** | El sistema debe presentar al Administrador General un panel con el estado de todos los contratos, destacando los que expiran en 30 días o menos. | 1. Muestra institución, paquete, estado, fecha de expiración y días restantes. 2. Los próximos a expirar se destacan visualmente y con icono. 3. Permite filtrar por estado. | A | DER |
| **RF-29** | El sistema debe permitir al Administrador General suspender o reactivar manualmente el acceso de una institución completa. | 1. La suspensión surte efecto inmediato para todos los usuarios de esa institución. 2. Los usuarios suspendidos conservan acceso de solo lectura (RN-05). 3. La reactivación restablece los permisos. 4. Toda suspensión exige capturar un motivo. | A | DER |
| **RF-86** | El sistema debe ofrecer al Administrador de Institución el paquete superior cuando la institución alcance alguno de los límites de su paquete. | 1. La oferta se muestra cuando se rechaza un alta por límite de artículos (RF-33) o de cuentas de Encargado (RF-31), o al alcanzar el límite de almacenamiento (RN-20). 2. Se listan los paquetes activos con límites mayores, con su precio. 3. Desde la oferta se accede al cambio de paquete (RF-87). | M | ENT · DEC-37 |
| **RF-87** | El sistema debe permitir al Administrador de Institución cambiar por sí mismo el paquete de su institución a uno superior. | 1. Solo se ofrecen paquetes activos con límites mayores a los vigentes. 2. El cobro se procesa a través de la pasarela (RF-51). 3. Los nuevos límites se aplican al confirmarse el pago. 4. Se notifica al Administrador General (RF-53). 5. El tratamiento del cobro a mitad de periodo está pendiente (Anexo B, D-08). | M | ENT · DEC-37 |
| **RF-88** | El sistema debe renovar automáticamente la suscripción de cada institución al término de su periodo. | 1. Al vencer el periodo se cobra el mismo paquete con la misma periodicidad a través de la pasarela. 2. Si el cobro se confirma, la fecha de expiración se extiende un periodo. 3. Si el cobro falla, se aplica RN-05. 4. No se ejecuta si la institución canceló su renovación; el mecanismo de cancelación está pendiente (Anexo B, D-02). 5. Se notifica al Administrador General (RF-53). | M | DEC-37 |
| **RF-89** | El sistema debe eliminar la información de una institución cuyo contrato venció sin pago, al concluir el plazo de gracia de 30 días. | 1. Durante el plazo de gracia la institución opera en solo lectura (RN-05). 2. Si paga dentro del plazo, se reactiva sin pérdida de información. 3. Al concluir el plazo sin pago, se elimina la información de la institución. 4. El mecanismo de ejecución, el aviso previo y el destino de la bitácora de auditoría están pendientes (Anexo B, D-03). | M | DEC-33 |

## 3.4 Módulo M4 — Gestión de áreas y responsables

Los requerimientos de este módulo se detallan en la Tabla 13.

*Tabla 13. Requerimientos del módulo M4*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-30** | El sistema debe permitir al Administrador de Institución crear, editar y consultar las áreas operativas de su organización. | 1. El nombre del área es único dentro de la institución. 2. Se captura nombre y descripción. 3. El número de áreas no está limitado por el paquete. 4. Los Encargados de Área se vinculan conforme a RF-31. | A | ENT · DEC-35 |
| **RF-31** | El sistema debe permitir al Administrador de Institución registrar cuentas con rol Encargado de Área y vincularlas a una o más áreas. | 1. Todo Encargado queda vinculado al menos a un área. 2. Se rechaza el alta si se alcanzó el límite de cuentas de Encargado del paquete (RN-03) y se ofrece el paquete superior (RF-86). 3. El alta dispara el pre-registro de RF-44. | A | ENT · DEC-35 |
| **RF-32** | El sistema debe permitir al Administrador de Institución desactivar un área, ocultándola para solicitudes futuras y conservando sus registros. | 1. El área desactivada no aparece en el catálogo de solicitud. 2. Los préstamos de esa área permanecen consultables. 3. Se impide la desactivación si el área tiene reservas o préstamos activos. | M | DER |

## 3.5 Módulo M5 — Gestión de inventario

Los requerimientos de este módulo se detallan en la Tabla 14.

*Tabla 14. Requerimientos del módulo M5*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-33** | El sistema debe permitir al Encargado de Área registrar artículos en el inventario de su área, capturando nombre, categoría, identificador único y características técnicas. | 1. Los cuatro campos son obligatorios. 2. El identificador es el número de serie o de inventario; en los espacios, una clave interna que captura el Encargado. 3. Se rechaza un identificador ya existente en la institución (RN-06). 4. Se rechaza el alta si se alcanzó el límite de artículos del paquete (RN-03) y se ofrece el paquete superior (RF-86). 5. Las características técnicas admiten texto libre de hasta 500 caracteres. | A | ENT · DEC-38 |
| **RF-34** | El sistema debe permitir al Encargado de Área consultar un catálogo tabular de su inventario, con filtros por categoría, estado operativo y nombre. | 1. Los tres filtros son combinables. 2. La tabla pagina a partir de 25 registros. 3. Solo muestra artículos de las áreas asignadas al Encargado (RN-07). | A | DER |
| **RF-35** | El sistema debe permitir al Encargado de Área modificar manualmente el estado operativo de un artículo. | 1. Los estados disponibles son `Disponible`, `En Mantenimiento`, `Fuera de servicio` y `Baja Definitiva` (Tabla 7). 2. Se rechaza el cambio a un estado distinto de `Disponible` si el artículo tiene reservas futuras, salvo que se cancelen explícitamente. 3. Todo cambio de estado queda en la bitácora de auditoría. 4. Se exige motivo al pasar a `Baja Definitiva` o a `Fuera de servicio`. | A | ENT · DEC-34 |
| **RF-36** | El sistema debe permitir al Encargado de Área editar la información descriptiva de un artículo, a excepción de su identificador. | 1. El campo identificador aparece deshabilitado. 2. Los demás campos son editables. 3. El cambio queda registrado en la bitácora. | M | DER |
| **RF-68** | El sistema debe permitir clasificar cada categoría de inventario como *homogénea* o *diferenciada*, determinando con ello la forma en que el solicitante selecciona sus unidades. | 1. Toda categoría tiene esta clasificación. 2. En categorías homogéneas el solicitante indica cantidad y el sistema asigna unidades libres. 3. En categorías diferenciadas el solicitante elige la unidad concreta, con sus características a la vista. 4. La clasificación la define el Administrador de Institución. | A | DEC-09 |
| **RF-90** | El sistema debe permitir al Administrador de Institución crear, editar y consultar las categorías de inventario. | 1. El nombre de la categoría es único dentro de la institución. 2. Toda categoría se crea con su clasificación (RF-68). 3. Las categorías creadas están disponibles para el registro de artículos (RF-33). | A | DER |
| **RF-98** | El sistema debe permitir al Administrador de Institución consultar el inventario de todas las áreas de su institución. | 1. La consulta es de solo lectura. 2. Permite filtrar por área, categoría y estado operativo. 3. Muestra el área a la que pertenece cada artículo. | M | ENT · DEC-32 |

## 3.6 Módulo M6 — Solicitudes y eventos

Los requerimientos de este módulo se detallan en la Tabla 15.

*Tabla 15. Requerimientos del módulo M6*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-37** | El sistema debe permitir al solicitante crear, desde la aplicación móvil, un evento para solicitar equipo o espacios. | 1. Se capturan nombre, objetivo, justificación, lugar, fecha y hora de inicio y de fin del evento, fecha y hora de recogida y fecha y hora de devolución; todos son obligatorios. 2. La fecha de inicio es posterior a la actual (RN-09). 3. El fin del evento es posterior a su inicio. 4. La recogida no es posterior al inicio del evento y la devolución no es anterior a su fin. 5. La recogida y la devolución aplican a todos los artículos del evento. 6. Pueden crearlo el Usuario Final y el Encargado de Área. 7. La funcionalidad **no** está disponible en la plataforma web. | A | ENT · DEC-12 · DEC-23 · DEC-24 |
| **RF-38** | El sistema debe proveer un buscador de catálogo que muestre al solicitante los artículos que puede solicitar para el intervalo entre la recogida y la devolución. | 1. Excluye los artículos cuyo estado operativo no sea `Disponible` (RN-08). 2. Excluye los que tengan una ocupación traslapada con el intervalo, salvo lo previsto en RF-64. 3. Considera la holgura configurada entre préstamos (RN-11). 4. Permite filtrar por categoría y por área. | A | ENT |
| **RF-39** | El sistema debe fragmentar automáticamente la solicitud entre varias áreas cuando una sola no cubra la cantidad pedida. | 1. El carrito muestra la procedencia por área de cada artículo. 2. La fragmentación es automática. 3. Se prioriza concentrar en la menor cantidad de áreas posible. | A | ENT |
| **RF-67** | El sistema debe calcular y presentar de forma explícita la cantidad no cubierta cuando la disponibilidad sea parcial, permitiendo al solicitante continuar con lo disponible o cancelar. | 1. Se muestra la cantidad cubierta sobre la solicitada, por ejemplo `Mesas: 4 de 5`. 2. Se ofrecen ambas opciones de forma excluyente. 3. Si el solicitante continúa, la solicitud registra el faltante. | A | ENT · DEC-14 |
| **RF-59** | Al confirmar la solicitud, el sistema debe **retener provisionalmente** las unidades seleccionadas, en espera de la aprobación del Encargado de Área. | 1. Las unidades retenidas no aparecen disponibles para otros solicitantes en ese intervalo, salvo lo previsto en RF-64. 2. La solicitud queda en estado `Pendiente de aprobación`. 3. La retención registra su fecha de expiración. 4. La retención **no** transfiere responsabilidad material (RN-10). | A | DEC-01 |
| **RF-40** | El sistema debe convertir la retención en **reserva en firme** al aprobarse la solicitud. | 1. La conversión ocurre solo tras la aprobación. 2. La verificación de traslape y la creación de la reserva se ejecutan en una sola transacción con bloqueo (RNF-10). 3. La ocupación de la unidad pasa a `Reservada` en el intervalo; su estado operativo no cambia. | A | ENT · DEC-01 |
| **RF-41** | El sistema debe generar un archivo en formato iCalendar (.ics) por cada préstamo asignado. | 1. El archivo es válido conforme al estándar iCalendar. 2. Incluye nombre, lugar, recogida, devolución, responsable y listado de equipo. 3. Se adjunta a la alerta de nueva solicitud del Encargado de Área (RF-91). 4. Se ofrece al solicitante al confirmar su solicitud. 5. Se importa correctamente en Google Calendar y en Outlook. | M | ENT |
| **RF-42** | El sistema debe enviar recordatorios automáticos al solicitante y a los Encargados de Área involucrados, 48 y 24 horas antes de la recogida. | 1. Se envían ambos recordatorios. 2. Se entregan por correo y por notificación *push*. 3. Indican fecha, lugar, listado de equipo y el responsable del evento. 4. Una solicitud creada con menos de 48 horas de anticipación recibe solo los recordatorios aún aplicables. | A | ENT |
| **RF-43** | El sistema debe permitir al solicitante consultar en la aplicación móvil sus solicitudes y el estado de cada una. | 1. Muestra los estados de la Tabla 8. 2. Permite filtrar por estado y por rango de fechas. 3. Cada registro permite ver su detalle completo. | A | DER |

## 3.7 Módulo M7 — Aprobación, cancelación y prioridad

Los requerimientos de este módulo se detallan en la Tabla 16.

*Tabla 16. Requerimientos del módulo M7*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-60** | El sistema debe presentar al Encargado de Área una bandeja con las solicitudes pendientes de aprobación que afecten a su área, ordenadas por fecha de solicitud. | 1. El orden es estrictamente cronológico de llegada (RN-02). 2. Muestra solicitante, su tipo de usuario (RF-55), evento, recogida, devolución, equipo solicitado y tiempo restante de retención. 3. Incluye la advertencia de faltas previas (RF-63). 4. Solo muestra solicitudes que involucren artículos de sus áreas. | A | ENT · DEC-01 · DEC-31 |
| **RF-61** | El sistema debe permitir al Encargado de Área aprobar o rechazar una solicitud, capturando motivo en caso de rechazo. | 1. La aprobación convierte la retención en reserva (RF-40). 2. El rechazo libera las unidades de inmediato. 3. El motivo es obligatorio al rechazar. 4. Cuando la solicitud se fragmenta entre varias áreas, **cada Encargado aprueba la parte que le corresponde**, y la solicitud avanza con las partes aprobadas. 5. El solicitante es notificado (RF-96). | A | ENT · DEC-01 |
| **RF-62** | El sistema debe liberar automáticamente las unidades retenidas cuando expire el plazo de aprobación sin que el Encargado haya resuelto. | 1. El plazo es el configurado en los parámetros de la institución, 24 horas por omisión. 2. Si la recogida ocurre antes del vencimiento, la retención caduca al 50 % del tiempo restante hasta la recogida. 3. Al liberar, se notifica al solicitante y al Encargado. 4. La solicitud pasa a estado `Expirada`. | A | DEC-13 |
| **RF-63** | El sistema debe advertir al Encargado de Área, al revisar una solicitud, cuando el solicitante registre entregas tardías o incidencias previas. | 1. La advertencia indica el número de entregas tardías y de incidencias del solicitante. 2. Es visible antes de aprobar. 3. No impide la aprobación: es informativa. 4. Las entregas tardías se cuentan aunque su sanción esté desactivada (RN-14). | M | ENT |
| **RF-64** | El sistema debe mostrar al solicitante, en el catálogo, los artículos retenidos o reservados por usuarios de nivel jerárquico inferior al suyo, como solicitables por desplazamiento jerárquico, sin revelar la identidad del poseedor. | 1. Solo se muestran los ocupados por niveles estrictamente inferiores. 2. No se revela quién los tiene. 3. Los ocupados por niveles iguales o superiores permanecen ocultos. 4. Se distinguen visualmente de los libres. | M | DEC-10 · DEC-28 |
| **RF-65** | *Eliminado en la versión 1.1.* La solicitud de prioridad con justificación se sustituye por el desplazamiento jerárquico automático (RF-92). | — | — | DEC-28 |
| **RF-66** | *Eliminado en la versión 1.1.* La bandeja de arbitraje se sustituye por el desplazamiento jerárquico automático (RF-92). | — | — | DEC-28 |
| **RF-92** | El sistema debe liberar automáticamente la ocupación de un usuario de menor nivel jerárquico cuando un usuario de mayor nivel confirme una solicitud sobre la misma unidad en un intervalo traslapado. | 1. La liberación no requiere la intervención de ningún rol. 2. Solo desplaza ocupaciones retenidas o reservadas de niveles estrictamente inferiores; entre niveles iguales rige RN-02. 3. El afectado recibe notificación y decide conforme a RF-47. 4. El desplazamiento queda en la bitácora de auditoría. 5. Están pendientes el efecto de un rechazo o expiración posterior de la solicitud de mayor nivel (Anexo B, D-05) y su aplicación a unidades ya entregadas (D-06). | M | ENT · DEC-28 |
| **RF-46** | El sistema debe permitir al Administrador de Institución y al Encargado de Área cancelar de forma parcial o total la solicitud de un usuario. | 1. El Encargado de Área solo cancela unidades de sus áreas. 2. El Administrador de Institución puede cancelar cualquier solicitud de su institución. 3. Exige capturar un motivo. 4. Libera de inmediato la ocupación de las unidades canceladas. 5. El solicitante es notificado (RF-97) y decide conforme a RF-47. | A | ENT · DEC-24 |
| **RF-84** | El sistema debe permitir al solicitante cancelar total o parcialmente su propia solicitud desde la aplicación móvil. | 1. Puede cancelar el evento completo o artículos individuales. 2. El motivo es obligatorio en ambos casos. 3. Solo aplica a unidades que aún no se han entregado. 4. Libera de inmediato la ocupación de las unidades canceladas. 5. Si la cancelación se hace con menos antelación que la configurada (RN-15), se permite y se registra una falta por cancelación tardía. 6. Los Encargados de las áreas afectadas son notificados (RF-97). | A | ENT · DEC-22 |
| **RF-47** | El sistema debe permitir al solicitante decidir el destino de su evento cuando otro rol cancele o el sistema desplace alguna de sus unidades. | 1. Se ofrecen tres opciones excluyentes: buscar un sustituto (RF-93), continuar con los artículos restantes o cancelar el evento completo. 2. La opción de continuar solo se ofrece si quedan artículos. 3. Si cancela, se liberan los artículos restantes. 4. Si no responde antes del inicio del evento, se mantiene el evento con lo restante. | A | ENT · DEC-29 |
| **RF-93** | El sistema debe buscar, a petición del solicitante, una unidad sustituta para cada unidad cancelada o desplazada. | 1. El sustituto pertenece a la misma categoría. 2. Cumple las condiciones del catálogo (RF-38) para el mismo intervalo. 3. El sistema lo propone y el solicitante lo acepta o lo descarta. 4. El sustituto aceptado sigue el flujo de retención y aprobación (RF-59, RF-61). 5. Si no hay sustituto, se informa y se ofrecen las demás opciones de RF-47. | M | ENT · DEC-29 |
| **RF-48** | El sistema debe bloquear temporalmente la creación de solicitudes al solicitante que supere la tolerancia de faltas sancionables configurada por la institución. | 1. Son sancionables las entregas tardías, cuando el parámetro "¿La entrega tardía genera sanción?" está activo, y los *no-show*, cuando "¿El *no-show* genera sanción?" está activo. 2. El tratamiento de las faltas por cancelación tardía está pendiente (Anexo B, D-09). 3. Al superarse la tolerancia, se inhabilita la creación de solicitudes por la duración configurada. 4. El usuario bloqueado recibe notificación con la fecha de término. 5. El Administrador de Institución puede levantar el bloqueo capturando un motivo. | A | ENT · DEC-36 |
| **RF-99** | El sistema debe permitir al Administrador de Institución consultar todos los eventos de su institución con su estado. | 1. Muestra evento, solicitante, áreas involucradas, recogida, devolución y estado (Tabla 8). 2. Permite filtrar por área, estado y rango de fechas. 3. Desde la consulta se accede a la cancelación (RF-46). | A | ENT · DEC-32 |

## 3.8 Módulo M8 — Entrega de equipo

Los requerimientos de este módulo se detallan en la Tabla 17. Se aplican por igual al equipo y a los espacios (RN-12).

*Tabla 17. Requerimientos del módulo M8*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-10** | El sistema debe permitir al Encargado de Área consultar, desde la plataforma web, las solicitudes aprobadas con recogida programada para el día en curso. | 1. Muestra únicamente las del día. 2. Agrupa por solicitante. 3. Indica hora de recogida y equipo a entregar. 4. Solo muestra artículos de sus áreas. | A | ENT |
| **RF-11** | El sistema debe permitir al Encargado de Área editar la lista de equipo al momento de la entrega, marcando artículos individuales como no disponibles sin cancelar la solicitud completa. | 1. Se pueden marcar artículos individualmente. 2. Se exige motivo por cada artículo excluido. 3. La solicitud continúa con los artículos restantes. 4. Los artículos excluidos se liberan y pueden pasar a `En Mantenimiento`. | A | ENT |
| **RF-12** | El sistema debe generar en la plataforma web un código QR único y temporal que represente la lista final de equipo a entregar. | 1. El código es único por operación de entrega. 2. Su vigencia es la configurada en los parámetros, 10 minutos por omisión. 3. Es de un solo uso. 4. Se genera y muestra en un máximo de 1.5 segundos (RNF-04). | A | ENT |
| **RF-13** | El sistema debe mostrar al solicitante, en la aplicación móvil, la lista consolidada del equipo que está por recibir, destacando los artículos excluidos por el Encargado. | 1. El solicitante elige primero el área de la que recibe. 2. Se distinguen visualmente los entregados de los excluidos. 3. Se muestra el motivo de cada exclusión. 4. El solicitante confirma haber revisado la lista antes de escanear. | A | ENT |
| **RF-14** | El sistema debe registrar la transferencia de responsabilidad al solicitante en el momento en que este escanee el código QR de entrega. | 1. La transferencia se registra solo tras el escaneo exitoso. 2. Se registran fecha, hora, solicitante, Encargado y artículos. 3. Un código expirado o ya consumido se rechaza con mensaje explicativo. | A | ENT |
| **RF-15** | El sistema debe cambiar automáticamente a `En préstamo` la ocupación de las unidades entregadas una vez escaneado el código. | 1. El cambio es automático e inmediato. 2. Abarca únicamente las unidades efectivamente entregadas. 3. Se completa en un máximo de 2 segundos (RNF-05). | A | ENT |
| **RF-94** | El sistema debe enviar al solicitante un comprobante digital de la entrega. | 1. Se entrega por correo y por notificación *push*. 2. Detalla artículos entregados, artículos excluidos, fecha, hora y Encargado que entregó. 3. Se emite dentro de los 5 minutos posteriores al escaneo. | M | ENT · DEC-39 |

## 3.9 Módulo M9 — Devolución de equipo e incidencias

Los requerimientos de este módulo se detallan en la Tabla 18. Se aplican por igual al equipo y a los espacios (RN-12). La entrega y la devolución siguen el mismo flujo: la web del área muestra el QR y el solicitante lo escanea con el móvil (DEC-25).

*Tabla 18. Requerimientos del módulo M9*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-16** | El sistema debe permitir al Encargado de Área consultar en la plataforma web los préstamos activos pendientes de devolución. | 1. Muestra solicitante, artículos, fecha de entrega y fecha compromiso de devolución. 2. Destaca los vencidos. 3. Permite filtrar por usuario y por estado de vencimiento. | A | ENT |
| **RF-17** | El sistema debe permitir al Encargado de Área seleccionar, dentro de un préstamo activo, los artículos que el solicitante devuelve en ese momento, admitiendo devoluciones parciales. | 1. Permite seleccionar artículos individualmente. 2. Los no devueltos permanecen `En préstamo`. 3. El préstamo se cierra solo al devolverse la totalidad. | A | ENT |
| **RF-69** | El sistema debe permitir al Encargado de Área registrar, por cada artículo devuelto, su condición como `OK`, `Dañado` o `No devuelto`, con nota y fotografía opcional. | 1. Todo artículo recibe una de las tres condiciones. 2. `Dañado` y `No devuelto` exigen nota descriptiva. 3. La fotografía es opcional, se resguarda asociada a la incidencia y cuenta para el límite de almacenamiento (RN-20). 4. La incidencia queda vinculada al préstamo, al artículo y al usuario responsable. | A | ENT · DEC-15 |
| **RF-70** | El sistema debe cambiar automáticamente a `En Mantenimiento` el estado operativo de todo artículo registrado como dañado. | 1. El cambio es automático. 2. El artículo deja de aparecer en el catálogo de solicitud. 3. El Encargado puede devolverlo a `Disponible` tras su reparación, capturando una nota de resolución. | A | DEC-15 |
| **RF-71** | El sistema debe permitir consultar las incidencias por artículo y por usuario. | 1. Por artículo: muestra todas sus incidencias con fecha, tipo, responsable y resolución. 2. Por usuario: muestra las incidencias que le fueron atribuidas. 3. Ambas consultas son exportables. | M | ENT |
| **RF-18** | El sistema debe generar en la plataforma web un código QR de liberación correspondiente a los artículos verificados y recibidos por el Encargado. | 1. El código representa únicamente los artículos efectivamente recibidos. 2. Su vigencia es la configurada en los parámetros. 3. Es de un solo uso. | A | ENT · DEC-25 |
| **RF-19** | El sistema debe liberar al solicitante de la responsabilidad de los equipos en el momento en que escanee el código QR de devolución. | 1. El solicitante elige primero el área a la que devuelve. 2. La liberación ocurre solo tras el escaneo exitoso. 3. Se registran fecha, hora y artículos liberados. 4. Los artículos con incidencia quedan liberados, pero con la incidencia registrada a nombre del solicitante. | A | ENT · DEC-25 |
| **RF-20** | El sistema debe enviar al solicitante una notificación y un comprobante digital confirmando la devolución. | 1. Se entrega por correo y por notificación *push*. 2. El comprobante detalla artículos, fecha, hora, Encargado receptor e incidencias registradas. 3. Se emite dentro de los 5 minutos posteriores al escaneo. | A | ENT |
| **RF-21** | El sistema debe liberar la ocupación de los artículos devueltos sin incidencia, habilitando su reserva para solicitudes futuras. | 1. Solo los artículos sin incidencia quedan libres con estado operativo `Disponible`. 2. Los dañados pasan a `En Mantenimiento` (RF-70). 3. La disponibilidad considera la holgura configurada (RN-11). | A | ENT |
| **RF-72** | El sistema debe enviar al solicitante un recordatorio previo al vencimiento del plazo de devolución. | 1. La antelación es la configurada en los parámetros, 15 minutos por omisión. 2. Se entrega por notificación *push* y por correo. 3. Indica artículos, hora límite y área de devolución. | A | ENT |
| **RF-95** | El sistema debe alertar al solicitante cuando su préstamo alcance la hora límite de devolución y mientras permanezca vencido. | 1. La primera alerta se envía a la hora límite. 2. Mientras el préstamo siga vencido, la alerta se repite con la frecuencia configurada, 60 minutos por omisión. 3. Se entrega por notificación *push*. 4. Las alertas cesan al registrarse la devolución. | M | ENT · DEC-30 |
| **RF-73** | El sistema debe detectar las reservas no recogidas y liberarlas conforme a la política de la institución. | 1. El margen para declarar el *no-show* es el configurado, 60 minutos por omisión desde la hora de recogida. 2. Al vencer, las unidades se liberan automáticamente y la solicitud pasa a `No recogida`. 3. Si el parámetro lo establece, el *no-show* se registra como falta. 4. Si el parámetro lo establece, esa falta es sancionable (RF-48). 5. El solicitante es notificado de la liberación. | A | ENT · DEC-16 |
| **RF-100** | El sistema debe permitir al Administrador de Institución consultar los préstamos activos de todas las áreas de su institución. | 1. Muestra área, solicitante, artículos, fecha compromiso de devolución y si está vencido. 2. Permite filtrar por área y por estado de vencimiento. 3. La consulta es de solo lectura. | M | ENT · DEC-32 |
| **RF-102** | El sistema debe permitir al Encargado de Área consultar los préstamos concluidos de sus áreas. | 1. Muestra solicitante, artículos, fecha de entrega y fecha de devolución. 2. Permite filtrar por solicitante, artículo y rango de fechas. 3. Solo muestra préstamos de sus áreas (RN-07). | M | ENT |

## 3.10 Módulo M10 — Parámetros de institución

Los requerimientos de este módulo se detallan en la Tabla 19 y los parámetros que configura, en la Tabla 20.

*Tabla 19. Requerimientos del módulo M10*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-74** | El sistema debe proveer al Administrador de Institución un panel para configurar los parámetros de operación de su institución. | 1. Permite configurar los doce parámetros de la Tabla 20. 2. Cada parámetro presenta su valor de fábrica y admite restauración. 3. Los cambios se aplican a las operaciones posteriores, sin alterar las reservas vigentes. 4. Todo cambio queda en la bitácora de auditoría. | A | DEC-17 |

*Tabla 20. Parámetros configurables y valores de fábrica*

| Parámetro | Valor de fábrica | Requerimiento que lo consume |
|---|---|---|
| Holgura entre préstamos | 15 min | RF-38, RF-21, RN-11 |
| Vigencia del código QR | 10 min | RF-12, RF-18 |
| Antelación mínima para cancelar | 24 h | RN-15, RF-84 |
| Aviso previo a la devolución | 15 min | RF-72 |
| Frecuencia de la alerta de préstamo vencido | 60 min | RF-95 |
| Plazo de aprobación y retención | 24 h | RF-62 |
| ¿La entrega tardía genera sanción? | No | RF-48, RN-14 |
| Tolerancia de faltas sancionables | 2 faltas | RF-48 |
| Duración del bloqueo por sanción | 15 días | RF-48 |
| Margen para declarar *no-show* | 60 min | RF-73 |
| ¿El *no-show* cuenta como falta? | Sí | RF-73 |
| ¿El *no-show* genera sanción? | No | RF-73, RF-48 |

## 3.11 Módulo M11 — Reportes

Los requerimientos de este módulo se detallan en la Tabla 21. El Encargado de Área consulta los reportes de sus áreas y el Administrador de Institución, los de todas (RF-101).

*Tabla 21. Requerimientos del módulo M11*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-75** | El sistema debe generar un reporte de uso por artículo, indicando número de préstamos, horas acumuladas de uso y lugares donde se ha utilizado. | 1. Permite filtrar por rango de fechas, categoría y área. 2. Muestra los tres indicadores por artículo. 3. Ordenable por cualquier columna. | M | ENT |
| **RF-76** | El sistema debe generar un reporte de calendario de actividades del área, mostrando cómo está comprometido su equipo y sus espacios en un periodo. | 1. Presenta vista mensual y semanal. 2. Muestra evento, solicitante, artículos y horario. 3. Exportable a PDF y a formato iCalendar. | M | ENT |
| **RF-77** | El sistema debe generar un reporte de cumplimiento que distinga quién recogió el equipo y quién no, y quién devolvió a tiempo y quién no. | 1. Distingue las cuatro situaciones. 2. Permite filtrar por rango de fechas, área y usuario. 3. Muestra totales y porcentajes. 4. Incluye las entregas tardías aunque su sanción esté desactivada. | M | ENT |
| **RF-78** | El sistema debe generar un reporte de cancelaciones indicando evento, responsable de la cancelación, motivo y fecha. | 1. Incluye cancelaciones totales y parciales. 2. Distingue si canceló el solicitante, el Encargado de Área, el Administrador de Institución o el desplazamiento jerárquico. 3. Muestra el motivo capturado. | M | ENT |
| **RF-79** | El sistema debe generar un reporte de *ranking* de solicitantes, ordenado por número de solicitudes en el periodo. | 1. Permite filtrar por rango de fechas y área. 2. Muestra solicitudes totales, aprobadas, rechazadas y canceladas por usuario. | B | ENT |
| **RF-80** | El sistema debe generar un reporte de eventos ordenados por duración, identificando los más largos y los más cortos. | 1. Ordenable de forma ascendente y descendente. 2. Muestra evento, solicitante, duración y cantidad de artículos. 3. Permite filtrar por periodo. | B | ENT |
| **RF-81** | El sistema debe permitir exportar todo reporte a formato CSV y PDF. | 1. Ambos formatos disponibles en todos los reportes. 2. La exportación respeta los filtros aplicados. 3. El PDF incorpora encabezado con institución, reporte, periodo y fecha de generación. | M | DER |
| **RF-101** | El sistema debe permitir al Administrador de Institución consultar los reportes de este módulo para todas las áreas de su institución. | 1. Todos los reportes de M11 admiten la opción "todas las áreas". 2. El Encargado de Área solo obtiene los de sus áreas (RN-07). | M | DEC-32 |

## 3.12 Módulo M12 — Notificaciones y mensajería

Los requerimientos de este módulo se detallan en la Tabla 22.

*Tabla 22. Requerimientos del módulo M12*

| ID | Requerimiento | Criterios de aceptación | Prio. | Origen |
|---|---|---|---|---|
| **RF-82** | El sistema debe proveer a cada usuario una bandeja de notificaciones dentro del sistema, distinguiendo leídas y no leídas. | 1. Conserva las notificaciones de los últimos 12 meses. 2. Distingue leídas de no leídas. 3. Muestra contador de pendientes. 4. Permite marcar como leída individualmente y en conjunto. | M | DEC-20 |
| **RF-83** | El sistema debe entregar cada notificación por los canales que correspondan a su tipo: correo electrónico, notificación *push* y bandeja interna. | 1. Las notificaciones formales (comprobantes, contratos, cancelaciones) se entregan por correo. 2. Las inmediatas (recordatorios, aprobaciones, alertas) se entregan por *push*. 3. **Todas** se registran en la bandeja interna. 4. El fallo de un canal no impide la entrega por los demás. | A | DEC-20 |
| **RF-91** | El sistema debe alertar al Encargado de Área cuando reciba una solicitud nueva que involucre artículos de sus áreas. | 1. La alerta indica solicitante, evento, recogida, devolución y artículos. 2. Adjunta el archivo .ics para agendarla (RF-41). 3. Se emite al confirmarse la solicitud (RF-59). | A | ENT · DEC-30 |
| **RF-96** | El sistema debe notificar al solicitante la aprobación o el rechazo de su solicitud. | 1. La aprobación indica quién presta, en qué área, qué día y a qué hora se recoge. 2. El rechazo indica el motivo capturado. 3. En solicitudes fragmentadas se notifica el resultado de cada parte. | A | ENT · DEC-30 |
| **RF-97** | El sistema debe notificar cada cancelación a las partes afectadas. | 1. Si cancela el Administrador de Institución o el Encargado de Área, se notifica al solicitante con el motivo. 2. Si cancela el solicitante, se notifica a los Encargados de las áreas afectadas con el motivo. 3. Si hay desplazamiento jerárquico, se notifica al afectado (RF-92). 4. La notificación indica si la cancelación fue total o parcial. | A | ENT · DEC-30 |
| **RF-49** | El sistema debe integrar un módulo de mensajería interna entre el solicitante y el Encargado de Área, vinculado al evento. | 1. La conversación está asociada al identificador del evento; no es un chat global. 2. Los mensajes se conservan para auditoría. 3. Cada mensaje nuevo genera notificación al destinatario. 4. La conversación queda en solo lectura al cerrarse el préstamo. | B | ENT |

---

# 4. Requerimientos no funcionales

Los requerimientos no funcionales se agrupan por característica de calidad en las Tablas 23 a 27. RNF-16 se eliminó en la versión 1.1 por duplicar RF-09.

## 4.1 Seguridad y privacidad

*Tabla 23. Requerimientos de seguridad y privacidad*

| ID | Requerimiento | Métrica y verificación | Prio. | Origen |
|---|---|---|---|---|
| **RNF-01** | La arquitectura debe garantizar el aislamiento de la información mediante **una base de datos independiente por institución**, de modo que ninguna consulta pueda alcanzar datos de otra institución. | **Métrica:** cero registros de otra institución accesibles. **Verificación:** prueba automatizada que, autenticada como institución A, intenta acceder por identificador a recursos de la institución B y obtiene respuesta 404 en el 100 % de los casos. | A | DEC-11 |
| **RNF-02** | El sistema no debe almacenar contraseñas en texto plano, empleando una función de resumen unidireccional con sal. | **Métrica:** cero contraseñas recuperables. **Verificación:** inspección de la tabla de usuarios; ninguna contraseña legible ni reversible. | A | DER |
| **RNF-03** | Toda comunicación entre las interfaces cliente y el servidor debe cifrarse mediante el protocolo seguro de transferencia de hipertexto (HTTPS). | **Métrica:** 100 % de las peticiones sobre seguridad de la capa de transporte (TLS) 1.2 o superior. **Verificación:** análisis de tráfico; toda petición en claro es rechazada. | A | DER |
| **RNF-16** | *Eliminado en la versión 1.1.* Su contenido se integró en RF-09. | — | — | — |

## 4.2 Rendimiento y eficiencia

*Tabla 24. Requerimientos de rendimiento y eficiencia*

| ID | Requerimiento | Métrica y verificación | Prio. | Origen |
|---|---|---|---|---|
| **RNF-04** | El sistema debe generar y mostrar el código QR en la plataforma web en un máximo de 1.5 segundos tras la confirmación de los artículos. | **Métrica:** ≤ 1,500 ms en el percentil 95. **Verificación:** medición instrumentada sobre 100 generaciones consecutivas. | A | DER |
| **RNF-05** | El procesamiento de la validación del código QR y la actualización de la ocupación no debe exceder 2 segundos con latencia de red ≤ 100 ms. | **Métrica:** ≤ 2,000 ms en el percentil 95, con latencia de red ≤ 100 ms. **Verificación:** medición instrumentada sobre 100 escaneos. | A | DER |
| **RNF-10** | El motor de reservas debe garantizar que **dos usuarios nunca puedan reservar la misma unidad en intervalos traslapados**, aun ante peticiones simultáneas. | **Métrica:** cero dobles reservas ante 50 peticiones concurrentes sobre la misma unidad e intervalo. **Verificación:** prueba de concurrencia automatizada; exactamente una petición triunfa y 49 reciben conflicto. | A | ENT |
| **RNF-15** | El sistema debe sostener una volumetría objetivo de 50 instituciones, 1,500 artículos por institución y 200 reservas diarias por institución. | **Métrica:** tiempo de respuesta de consultas de catálogo ≤ 1,000 ms en el percentil 95 bajo esa carga. **Verificación:** prueba de carga con datos sintéticos. | M | DER |

## 4.3 Disponibilidad y continuidad

*Tabla 25. Requerimientos de disponibilidad y continuidad*

| ID | Requerimiento | Métrica y verificación | Prio. | Origen |
|---|---|---|---|---|
| **RNF-11** | El sistema debe mantener una disponibilidad mínima del 99 % en horario hábil (lunes a viernes, 07:00 a 21:00, hora del centro de México). | **Métrica:** ≥ 99 % mensual, equivalente a un máximo de 3 horas de indisponibilidad al mes. **Verificación:** monitoreo continuo con reporte mensual. | M | DER |
| **RNF-12** | El sistema debe respaldar diariamente cada base de datos, con objetivo de punto de recuperación de 24 horas y objetivo de tiempo de recuperación de 4 horas. | **Métrica:** punto de recuperación ≤ 24 h; tiempo de recuperación ≤ 4 h. **Verificación:** simulacro mensual de restauración en el ambiente de pruebas, con acta de resultado. | M | DER |

## 4.4 Compatibilidad y usabilidad

*Tabla 26. Requerimientos de compatibilidad y usabilidad*

| ID | Requerimiento | Métrica y verificación | Prio. | Origen |
|---|---|---|---|---|
| **RNF-06** | La aplicación móvil debe acceder a la cámara del dispositivo para el escaneo de códigos QR. | **Métrica:** lectura exitosa en ≤ 3 segundos con iluminación de al menos 100 lux. **Verificación:** prueba en dispositivos físicos Android e iOS. | A | ENT |
| **RNF-07** | La plataforma web administrativa debe ser adaptable a resoluciones de escritorio desde 1024 × 768 píxeles sin pérdida de funcionalidad. | **Métrica:** cero funciones inaccesibles y cero desbordamientos horizontales a 1024 × 768. **Verificación:** inspección en las resoluciones 1024 × 768, 1366 × 768 y 1920 × 1080. | A | DER |
| **RNF-13** | La aplicación móvil debe operar en Android 8.0 (API 26) o superior y en iOS 13.0 o superior. | **Métrica:** instalación y operación correcta en las versiones mínimas. **Verificación:** prueba en dispositivo o emulador de cada versión mínima. | A | DER |
| **RNF-14** | La aplicación móvil debe manejar la ausencia de conectividad informando al usuario y encolando la confirmación de escaneo para reintentarla al restablecerse la red. | **Métrica:** cero lecturas perdidas por falta de red. **Verificación:** prueba con red deshabilitada durante el escaneo, seguida de su restablecimiento. | A | DER |

## 4.5 Mantenibilidad y portabilidad

*Tabla 27. Requerimientos de mantenibilidad y portabilidad*

| ID | Requerimiento | Métrica y verificación | Prio. | Origen |
|---|---|---|---|---|
| **RNF-08** | El *backend* debe registrar en una bitácora inmutable todas las transacciones de préstamo y devolución, capturando fecha, hora exacta, identificador del usuario que ejecutó la acción y el cambio de estado. | **Métrica:** 100 % de las transacciones registradas; cero registros modificables desde la aplicación. **Verificación:** prueba que intenta actualizar y eliminar registros de bitácora y es rechazada. | A | DER |
| **RNF-09** | La infraestructura debe estar contenerizada para garantizar ejecución idéntica en los ambientes de desarrollo, pruebas y producción. | **Métrica:** la aplicación se levanta desde cero con un solo comando en los tres ambientes, con versiones fijas de cada imagen. **Verificación:** despliegue en ambiente limpio. | A | DER |

Los requerimientos no funcionales de usabilidad y de mantenibilidad del código quedan pendientes (Anexo B, D-11).

---

# 5. Reglas de negocio

Las reglas de negocio se listan en la Tabla 28.

*Tabla 28. Reglas de negocio*

| ID | Regla | Requerimientos que la implementan | Configurable | Origen |
|---|---|---|---|---|
| **RN-01** | El sistema gestiona exclusivamente artículos propiedad de las instituciones cliente. No se admite el registro ni el préstamo de artículos personales entre usuarios. | RF-33 | No | DER |
| **RN-02** | La asignación de equipo se procesa bajo el modelo primero en llegar, primero en ser servido, con base en la disponibilidad. **Única excepción:** el desplazamiento jerárquico (RN-16). | RF-60, RF-92 | No | ENT · DEC-28 |
| **RN-03** | El sistema rechaza el alta de un artículo o de una cuenta de Encargado de Área si la institución alcanzó el límite correspondiente de su paquete vigente, y ofrece el paquete superior. | RF-33, RF-31, RF-86 | No | ENT · DEC-35 |
| **RN-04** | Ningún usuario puede registrarse si el dominio de su correo no coincide con alguno de los **patrones autorizados** de su institución. Cada patrón lleva asociados un nivel de jerarquía y un tipo de usuario. | RF-02, RF-55, RF-56 | Sí, por institución | ENT · DEC-06 |
| **RN-05** | Si el contrato de una institución se suspende o vence sin pago, todos sus roles pierden permisos de escritura y conservan únicamente lectura. Por impago, este estado dura un plazo de gracia de 30 días; al concluir sin pago, se elimina la información de la institución. | RF-29, RF-88, RF-89 | No | DER · DEC-33 |
| **RN-06** | El sistema impide registrar un artículo cuyo identificador (número de serie, de inventario o clave interna) ya exista dentro de la misma institución. | RF-33 | No | ENT |
| **RN-07** | El Encargado de Área solo tiene permisos de lectura y escritura sobre el inventario, las solicitudes y los préstamos de las áreas que le fueron asignadas. | RF-34, RF-10, RF-16, RF-46, RF-102 | No | ENT |
| **RN-08** | Para que un artículo sea visible y seleccionable en el catálogo, su estado operativo debe ser estrictamente `Disponible` y no debe tener una ocupación traslapada con el intervalo solicitado, salvo el desplazamiento jerárquico (RF-64). | RF-38, RF-64 | No | ENT · DEC-34 |
| **RN-09** | El sistema rechaza la creación de un evento cuya fecha y hora de inicio sea anterior a la fecha y hora actual del servidor. | RF-37 | No | DER |
| **RN-10** | La retención y la reserva **no** transfieren responsabilidad material al solicitante. La responsabilidad se transfiere únicamente con el escaneo del código QR de entrega. | RF-14, RF-59 | No | ENT |
| **RN-11** | La disponibilidad de un artículo se calcula a partir de su hora de devolución programada más una **holgura configurable**, de 15 minutos por omisión. | RF-38, RF-21, RF-74 | Sí, por institución | DEC-17 |
| **RN-12** | Los espacios físicos (aulas, módulos, auditorios) se tratan como artículos de inventario, identificados con una clave interna y sujetos a las mismas reglas de disponibilidad, horario, entrega y devolución con QR que el equipo. | RF-33, RF-38, M8, M9 | No | ENT · DEC-38 |
| **RN-13** | El sistema conserva toda la información operativa de cada institución mientras su suscripción esté vigente, sin límite de antigüedad. La información solo se elimina conforme a RN-05. | RF-89, RNF-08 | No | DEC-33 |
| **RN-14** | **Un préstamo no se extiende.** El solicitante debe devolver en la fecha y hora de devolución que él mismo estableció. El incumplimiento se registra siempre como entrega tardía; genera sanción solo si la institución lo activó. | RF-48, RF-63, RF-72, RF-95 | Sí, por institución (sanción) | ENT · DEC-36 |
| **RN-15** | La cancelación por el solicitante debe realizarse con una antelación mínima configurable respecto de la recogida, de 24 horas por omisión. Una cancelación con menor antelación se permite y genera una falta por cancelación tardía. | RF-84, RF-74 | Sí, por institución | ENT · DEC-17 · DEC-22 |
| **RN-16** | Un usuario de mayor nivel jerárquico **desplaza automáticamente** la ocupación de un usuario de menor nivel sobre la misma unidad e intervalo, sin intervención de ningún rol. El afectado es notificado y decide conforme a RF-47. | RF-64, RF-92, RF-47 | No | ENT · DEC-28 |
| **RN-17** | Cada institución opera sobre una base de datos física independiente. Ninguna operación del sistema puede cruzar datos entre bases de inquilinos. | RNF-01 | No | DEC-11 |
| **RN-18** | El nivel de jerarquía y el tipo de usuario se derivan automáticamente del patrón del correo electrónico. Únicamente el Administrador de Institución puede modificar el nivel, capturando un motivo. | RF-56, RF-57 | No | DEC-06 · DEC-31 |
| **RN-19** | Los paquetes de suscripción son entidades de datos creadas y administradas por el Administrador General. No son valores fijos del sistema. | RF-22, RF-23, RF-24 | Sí, por el Administrador General | DEC-21 |
| **RN-20** | El almacenamiento de archivos de una institución (fotografías de incidencias y comprobantes) no puede exceder el límite de su paquete vigente. El comportamiento al alcanzarlo está pendiente (Anexo B, D-01). | RF-22, RF-69, RF-86 | No | DEC-35 |

---

# 6. Matriz de trazabilidad

## 6.1 Trazabilidad hacia la entrevista

Cada afirmación del cliente se mapea al menos a un requerimiento en la Tabla 29. Mientras no exista la minuta `ECUISHARE-MIN-001`, las referencias apuntan a las líneas de `entrevistaMauro.txt`.

*Tabla 29. Trazabilidad entrevista → requerimientos*

| Línea | Afirmación del cliente | Requerimientos derivados |
|---|---|---|
| L3 | "Yo se lo voy a rentar a instituciones… puede ser educativo, puede ser empresarial" | RF-22, RF-26, RF-50, RN-04 |
| L3-L4 | "Pero consumes más, te ofrezco este paquete de mayor" | RF-86, RF-87 |
| L13 | "Lo que no puedo prestar no lo pongo en el sistema" | RN-08, RF-35 |
| L15-L16 | "No es lo mismo llevarme un cañón de tiro corto… por el número de serie" | RF-33, RN-06, RF-68 |
| L43 | "Digo qué día va a ser, qué estoy haciendo, cuál es el objetivo y qué materiales necesito" | RF-37 |
| L45 | "No solamente va a decir quién tiene, sino quién tiene y lo tiene disponible" | RF-38, RN-08, RF-39 |
| L47 | "Ya sé que nada más tengo 2 mesas de 3 que pedí" | RF-67 |
| L53-L54 | "Cuando yo le dé confirmar, entonces bloquea el producto para ese día" | RF-59, RF-40, RNF-10 |
| L54-L56 | "Le va a llegar una alerta a los dueños… lo quieres agendar… en su Outlook" | RF-91, RF-41 |
| L64 | "Uno o 2 días antes le va a recordar… aparece de responsable quien está organizando el evento" | RF-42 |
| L65 | "Ya sea que se imprima o que en el sistema mismo confirmemos" | RF-94 |
| L65-L66 | "Una cosa es que yo lo bloqueé y otra cosa es que yo fui por él" | RN-10, RF-14, RF-73 |
| L67 | "Un mecanismo que garantice que yo lo recibí… y otro… que yo lo entregué" | RF-12, RF-14, RF-18, RF-19 |
| L69, L99, L104 | "Mauro con la misma aplicación móvil lee el QR… primero eliges el área… un QR que tú desde la aplicación vas a escanear" | RF-13, RF-19, RNF-06 (L70-L72 se descarta: DEC-25) |
| L74 | "Lo quiero de 7 a 9 nada más… de 9 en adelante lo puedo prestar" | RF-38, RN-11 |
| L95 | "Lo quiero para el jueves… te lo regreso el viernes. Todo eso lo tengo que decir" | RF-37 |
| L100-L101 | "Se descompuso el cañón 2, entonces lo tachan… los tachecitos de los que no te entregaron" | RF-11, RF-13 |
| L105 | "Te mando mensaje de que ya entregaste los materiales sin ningún problema" | RF-20 |
| L123 | "Alguien administra las cuentas… si ya pagaron, cuánto les vence" | RF-27, RF-28 |
| L126 | "Esa persona va a dar de alta las áreas, después todos esos usuarios de área van a dar de alta los materiales" | RF-30, RF-31, RF-33 |
| L128 | "Para que yo me pueda firmar en la cuenta, debo estar en el dominio con el que se contrató" | RN-04, RF-56 |
| L145 | "No importa el número de áreas… más bien importa la cantidad de productos" | RF-22, RF-30, RN-03 |
| L163 | "La fecha de entrega tú la estableces" | RF-37, RN-14 |
| L185, L201 | "Un estatus como de sancionado… 2 marcas y la tercera ya es bloqueo" | RF-48, RF-74 |
| L201 | "Si el administrador dice, no importa que me lo entreguen después… no hay sanción" | RN-14, RF-48, Tabla 20 |
| L212 | "Te está solicitando Mauro, pero en la última entrega Mauro se retrasó" | RF-63 |
| L219 | "Si la solicitud viene desde un responsable de área, no de un mortal como yo, se puede cancelar la del mortal" | RF-37, RF-92, RN-16 |
| L228-L231 | "Yo soy Dios, va primero esta… ¿Te cancela tu actividad o busca otro espacio? Y eso desbloquea todo" | RF-92, RF-47, RF-93, RN-16 |
| L241-L242 | "Los demás pueden entrar a la aplicación si tienen cuentas del mismo dominio. Y se registran" | RF-56 |
| L243 | "A mí me llega que un alumno quiere un cañón, pues lo rechazo" | RF-61, RF-55, RF-60 |
| L244 | "Me pueden prestar el módulo cultural, que es un espacio" | RN-12 |
| L249 | "El sistema me dice que es un profesor" | RF-55, RF-60 |
| L250-L251 | "¿No puedo chatear y decirle… me puedes aclarar esto antes de aceptar?" | RF-49, RF-61 |
| L252 | "Ya que acepte el préstamo, le notifique así, te lo van a prestar fulano de tal a tal hora, tal día" | RF-96 |
| L261 | "Yo no voy a meter mis datos… como alumno me puedo registrar como maestro" | RF-55, RF-56, RF-85, RN-18 |
| L288-L290 | "Te llega a tu correo un mensaje… viene un enlace para que completes el registro" | RF-44, RF-45 |
| L291 | "Vas a poder consultar lo que tú prestas, quién lo tiene prestado, cuándo… si lo devolvió" | RF-16, RF-102 |
| L322 | "Si el evento te lo cancelan o tú lo cancelas, libera todo… la cancelación se hace anticipada" | RF-84, RN-15 |
| L336-L342 | "¿Por qué no lo puedes extender?… lo tengo que devolver anticipadamente" | RN-14, RF-48 |
| L348-L354 | "Que te mande alertas… ya es hora de entregarlo" | RF-95 |
| L364 | "Me va a recordar… unos 15 minutos antes" | RF-72 |
| L379, L386 | "Todos los equipos tienen número de inventario… o número de serie" | RF-33, RN-06 |
| L414 | "Como Netflix, tú no me das de alta… yo solicito meterme… cuando te pago ya aparezco" | RF-26, RF-50, RF-51, RF-52 |
| L424 | "Yo voy a poder ver a quién le presté, cuándo se lo presté, cuándo me lo devolvió" | RF-102, RF-77 |
| L447-L454 | "Lo conveniente sería un año… agosto 2025 ya no está" | RN-13 (desviación: DEC-33, Tabla 30) |
| L453 | "A quién le presté, quién lo dañó" | RF-69, RF-70, RF-71 |
| L463 | "Maria escuela o Maria bebé" (MariaDB) | Restricción C-03 |
| L473 | "Si se canceló, tú tienes que avisar que se canceló… se deshace toda la petición y queda disponible" | RF-84, RF-97 |
| L481 | "Me cancelan el mío, pues también me notifica" | RF-97 |
| L487 | "Vamos a dejárselo al administrador del espacio" | RF-46 |
| L488-L495 | "Nada más me cancelan un cañón… le digo a la máquina que me consiga otro… o cancelo totalmente" | RF-46, RF-47, RF-93 |
| L503 | "Ustedes son los ingenieros en software… tú debes colocar la información y después validar" | Sin requerimiento: delega en el equipo las decisiones de interfaz (`ECUISHARE-MAN-PRG`) |
| L518-L519 | "Si soy el administrador, yo no presto. Yo veo nada más mis áreas… puedo ver todos los eventos y cancelar uno" | RF-98, RF-99, RF-100, RF-46 |
| L520 | "Ahora soy el del área… lo primero que debo ver… lo que tengo prestado" | RF-16 |
| L535, L544 | "Deben respetar la de su empresa… Netflix es a renta y no tiene colores para que tú los elijas" | Restricción C-06 |
| L562-L563 | "El calendario de las actividades… quiénes sí vinieron… cuánto se ha usado cada cañón… los más largos… quién más ha pedido" | RF-75, RF-76, RF-77, RF-79, RF-80, RF-101 |
| L569-L575 | "Los cancelados… ¿Quién los canceló? ¿Por qué los cancelaron?" | RF-78, RF-84 |
| L579-L582 | "Mantenimiento, fuera de servicio… sí lo tengo, pero no lo puedo prestar" | RF-35, RN-08 |

## 6.2 Requerimientos sin origen en la entrevista

Los siguientes requerimientos derivan del análisis o de decisiones del equipo, no de una afirmación directa del cliente, y **requieren validación explícita** del cliente antes del hito LCA (Manual de Calidad, 3.6).

**Requerimientos funcionales (37):** RF-01, RF-03, RF-04, RF-05, RF-06, RF-08, RF-09, RF-23, RF-24, RF-25, RF-27, RF-28, RF-29, RF-32, RF-34, RF-36, RF-43, RF-50, RF-51, RF-52, RF-53, RF-54, RF-57, RF-58, RF-59, RF-62, RF-64, RF-68, RF-70, RF-74, RF-81, RF-82, RF-83, RF-88, RF-89, RF-90, RF-101.

**Requerimientos no funcionales (13):** RNF-01, RNF-02, RNF-03, RNF-04, RNF-05, RNF-07, RNF-08, RNF-09, RNF-11, RNF-12, RNF-13, RNF-14, RNF-15.

**Reglas de negocio (9):** RN-01, RN-05, RN-09, RN-11, RN-13, RN-17, RN-18, RN-19, RN-20.

**Criterios sin origen en la entrevista dentro de requerimientos de origen ENT:** RF-37, criterio 4 (orden de recogida, evento y devolución); RF-39, criterio 3 (concentrar en la menor cantidad de áreas); RF-42 (recordatorios referidos a la recogida); RF-47, criterio 4 (opción por omisión si el solicitante no responde); RF-73, criterio 1 (margen de *no-show* desde la recogida); prioridades de los RF nuevos (RF-84 a RF-102).

## 6.3 Decisiones que se apartan de lo expresado por el cliente

Las decisiones de la Tabla 30 difieren de lo dicho en la entrevista o agregan elementos que el cliente no mencionó. Quedan tomadas en esta versión; la firma del cliente en la Tabla 32 constituye su validación.

*Tabla 30. Decisiones que se apartan de lo expresado por el cliente*

| Decisión | Qué dijo el cliente | Qué establece esta versión | Requerimientos |
|---|---|---|---|
| DEC-26 | Entrar con la cuenta de la universidad, validada contra la institución (L259-L261). | Autenticación local en la versión 1, porque el producto también es para instituciones no educativas. | C-07, RF-02, RF-56 |
| DEC-33 | "Lo conveniente sería un año… agosto 2025 ya no está" (L447-L454). | Se conserva toda la información mientras la institución pague; tras el impago, 30 días de gracia y luego borrado. | RN-05, RN-13, RF-89 |
| DEC-35 | No mencionó el almacenamiento. | Límite de almacenamiento de archivos en el paquete. | RF-22, RN-20 |
| DEC-37 | No mencionó la renovación. | Renovación automática de la suscripción. | RF-88 |
| DEC-17, DEC-29 | No mencionó estos detalles. | Holgura de 15 min entre préstamos; continuar con lo restante si el solicitante no responde. | RN-11, RF-47 |

## 6.4 Resumen cuantitativo

El conteo de requerimientos vigentes de esta versión se muestra en la Tabla 31. No incluye los eliminados (RF-65, RF-66 y RNF-16).

*Tabla 31. Conteo de requerimientos*

| Tipo | Cantidad | Prioridad A | Prioridad M | Prioridad B |
|---|---|---|---|---|
| Requerimientos funcionales | 100 | 69 | 28 | 3 |
| Requerimientos no funcionales | 15 | 12 | 3 | 0 |
| Reglas de negocio | 20 | — | — | — |
| **Total** | **135** | — | — | — |

---

# 7. Aprobación de la línea base

Con la firma de este documento, las partes reconocen la especificación como **línea base de requisitos** del proyecto. A partir del hito LCA, toda modificación se tramita mediante Solicitud de Cambio conforme al Manual de Desarrollo. Las firmas se registran en la Tabla 32.

*Tabla 32. Firmas de aprobación de la línea base*

| Por el cliente | Por el equipo de desarrollo |
|---|---|
| **Mauro Sánchez Sánchez** | **Josue Joel Ortiz Torres, Jefe de Proyecto** |
| Fecha: ___/___/2026 | Fecha: ___/___/2026 |

---

# Anexo A. Decisiones por registrar en la Bitácora de Decisiones

Las decisiones de la Tabla 33 están tomadas. La Bitácora de Decisiones `ECUISHARE-BIT-001` debe registrarlas; DEC-22 a DEC-40 provienen de `RESOLUCIONES-AUDITORIA.md`.

*Tabla 33. Decisiones por registrar*

| Decisión | Contenido | Resolución de origen | Situación |
|---|---|---|---|
| DEC-01 | Retención provisional al confirmar y reserva en firme al aprobar | P-08 | Vigente |
| DEC-02 | Registro en autoservicio de la institución y activación al pagar | — | Vigente |
| DEC-04 | Pagos contra el entorno de pruebas de la pasarela | — | Vigente |
| DEC-06 | Niveles de jerarquía por patrón de correo; política de sesión | P-05a | Vigente |
| DEC-07 | Arbitraje de prioridad por el Administrador de Institución | P-07 | **Sustituida por DEC-28** |
| DEC-08 | Administrador de Institución como único rol que cancela solicitudes ajenas | P-06 | **Sustituida por DEC-24** |
| DEC-09 | Categorías homogéneas y diferenciadas | — | Vigente |
| DEC-10 | Catálogo que muestra unidades ocupadas por niveles inferiores | P-07 | Vigente |
| DEC-11 | Base de datos independiente por institución | — | Vigente |
| DEC-12 | Creación de eventos solo desde la aplicación móvil | P-03 | Vigente |
| DEC-13 | Caducidad de la retención (24 h, regla del 50 %) | P-08 | Vigente |
| DEC-14 | Disponibilidad parcial explícita | — | Vigente |
| DEC-15 | Registro de incidencias y paso automático a mantenimiento | — | Vigente |
| DEC-16 | Política de *no-show* | P-16a | Vigente |
| DEC-17 | Parámetros configurables por institución | P-01b | Vigente |
| DEC-18 | Autorregistro del Usuario Final | — | Vigente |
| DEC-20 | Canales de notificación y bandeja interna | — | Vigente |
| DEC-21 | Paquetes como datos configurables | — | Vigente |
| DEC-22 | Cancelación total o parcial por el solicitante, con motivo obligatorio; falta si es tardía | P-01a, P-01b, P-01c | Vigente |
| DEC-23 | Fecha y hora de recogida y de devolución por evento | P-02 | Vigente |
| DEC-24 | Los Encargados solicitan desde el móvil; el Administrador y el Encargado cancelan solicitudes ajenas | P-03, P-06 | Vigente |
| DEC-25 | Mismo flujo de QR en entrega y devolución (la web muestra, el móvil escanea) | P-04 | Vigente |
| DEC-26 | Autenticación local en la versión 1 | P-05a | Vigente |
| DEC-27 | Área de adscripción asignada por el Administrador de Institución | P-05b | Vigente |
| DEC-28 | Desplazamiento jerárquico automático | P-06, P-07 | Vigente |
| DEC-29 | Búsqueda de sustituto ante cancelación o desplazamiento | P-09 | Vigente |
| DEC-30 | Notificaciones a Encargado, aprobación o rechazo, cancelación y préstamo vencido (60 min) | P-10a, P-10b | Vigente |
| DEC-31 | Tipo de usuario asociado al patrón de correo, visible al aprobar | P-11 | Vigente |
| DEC-32 | Consultas del Administrador de Institución sobre todas las áreas | P-12 | Vigente |
| DEC-33 | Conservación de la información mientras se pague; 30 días de gracia y borrado tras impago | P-13a, P-13b, P-13c | Vigente |
| DEC-34 | Estado operativo `Fuera de servicio` | P-14 | Vigente |
| DEC-35 | Límites de paquete: artículos, cuentas de Encargado y almacenamiento; sin límite de áreas | P-15 | Vigente |
| DEC-36 | Sanción por entrega tardía desactivable (fábrica: No); el retraso se registra siempre | P-16b | Vigente |
| DEC-37 | Cambio de paquete en autoservicio y renovación automática | P-17a, P-17b | Vigente |
| DEC-38 | Espacios con clave interna y con entrega y devolución por QR | P-19a, P-19b | Vigente |
| DEC-39 | Comprobante digital de entrega | P-20 | Vigente |
| DEC-40 | Flutter (web y móvil), Laravel 12 y MariaDB | E-04 | Vigente |

# Anexo B. Pendientes de confirmación

Los puntos de la Tabla 34 no alteran los requerimientos aprobados. Se atienden después de la aprobación; los que modifiquen requerimientos se tramitan mediante Solicitud de Cambio.

*Tabla 34. Pendientes de confirmación*

| # | Pendiente | Afecta a |
|---|---|---|
| D-01 | Qué ocurre cuando la institución alcanza el límite de almacenamiento de archivos | RN-20, RF-69 |
| D-02 | Cómo cancela la institución su renovación automática | RF-88 |
| D-03 | Si el borrado tras el plazo de gracia es automático o requiere confirmación, si se avisa antes al Administrador de Institución y qué ocurre con la bitácora de auditoría | RF-89, RN-05 |
| D-04 | Nivel jerárquico de un Encargado de Área cuando actúa como solicitante (L219 sugiere que tiene prioridad sobre los usuarios finales) | RF-37, RF-92 |
| D-05 | Si la solicitud de mayor nivel que provocó un desplazamiento se rechaza o expira, ¿se restituye la ocupación del desplazado? | RF-92 |
| D-06 | Si el desplazamiento jerárquico aplica también a unidades ya entregadas (`En préstamo`) | RF-92 |
| D-07 | Estado de una solicitud fragmentada entre áreas cuando sus partes tienen resultados distintos | Tabla 8, RF-61 |
| D-08 | Cobro del cambio de paquete a mitad de periodo (proporcional, completo o al siguiente periodo) | RF-87 |
| D-09 | Si las faltas por cancelación tardía son sancionables | RF-48, RF-84 |
| D-10 | Si la antelación mínima de RN-15 aplica también a las cancelaciones del Administrador, del Encargado y al desplazamiento jerárquico | RN-15, RF-46, RF-92 |
| D-11 | Requerimientos no funcionales de usabilidad y de mantenibilidad del código (Manual de Calidad, Anexo B, punto 4) | Capítulo 4 |
| D-12 | Elaboración de la minuta `ECUISHARE-MIN-001` con acuse del cliente y de la bitácora `ECUISHARE-BIT-001` (Manual de Calidad, 10.1 y Tabla 39) | Toda la ERS |

*Fin de la Especificación de Requerimientos de Software.*
