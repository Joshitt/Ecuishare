# Backlog: app móvil Ecuishare (usuario final)

Generado con `/backlog` el 05/12/2026 a partir de `docs/Movil.txt` y
`docs/Requerimientos funcionales_Solamente.txt`. Cada historia se refina con `/historia N` y se programa con `/pareja`.
Los RF modificados y las decisiones están en `CLAUDE.md` (sección "Producto: contexto y decisiones del backlog").

## Contexto
App móvil de Ecuishare para el **usuario final**: crear eventos para solicitar equipo y espacios, seguirlos,
y recibir y devolver el equipo escaneando el QR que muestra la web del área.

Decisiones caras:
- Las cuentas quedan pendientes hasta que el Administrador de Institución les asigna nivel.
- La institución se identificará con un código guardado en el dispositivo (preparado, sin integrar).
- Notificaciones push.
- Escaneos encolados cuando no hay red (RNF-14).
- Android 8+ e iOS 13+.
- El desarrollador y Claude pueden modificar el backend.

## Backlog
1. Como usuario final, quiero iniciar sesión con mi correo y contraseña y ver "Mis eventos" con mi nombre, para empezar a usar la app. (RF-01, RF-02, RF-03, RF-04, RF-06)
2. Como usuario final, quiero que mi sesión siga abierta entre aperturas de la app, para no escribir mi contraseña cada vez. (RF-09) Requiere: #1
3. Como usuario final, quiero cerrar mi sesión con una confirmación previa, para que nadie use mi cuenta en este teléfono. (RF-08) Requiere: #1
4. Como usuario final, quiero crear mi cuenta y poder entrar cuando el administrador de mi institución me asigne mi nivel, para empezar a solicitar recursos. (RF-56 modificado) **Depende del backend**
5. Como usuario final, quiero restablecer mi contraseña desde el inicio de sesión, para recuperar el acceso si la olvido. (RF-01.3, RF-05) **Depende del backend**
6. Como usuario final, quiero ver mis eventos próximos y pasados con su estado y abrir su detalle, para saber en qué va cada solicitud. (RF-43 modificado) Requiere: #1
7. Como usuario final, quiero llenar los datos de mi evento, elegir del catálogo los recursos disponibles (por cantidad o por unidad) y confirmar, para que mi solicitud quede pendiente de aprobación. (RF-37, RF-38, RF-68, RF-59) Requiere: #1
8. Como usuario final, quiero ver de qué área viene cada artículo de mi solicitud, para saber a dónde ir a recogerlo. (RF-39) Requiere: #7
9. Como usuario final, quiero ver cuánto se cubre de lo que pedí cuando no hay suficiente y elegir entre continuar o cancelar, para no llevarme sorpresas. (RF-67) Requiere: #7. **Depende del backend** (registrar el faltante).
10. Como usuario final, quiero ver en el catálogo, marcados aparte, los recursos que tiene alguien de nivel inferior, para poder solicitarlos por prioridad. (RF-64) Requiere: #7. **Depende del backend**
11. Como usuario final, quiero agregar mi evento a mi calendario al confirmarlo, para tener presentes la recogida y la devolución. (RF-41) Requiere: #7
12. Como usuario final, quiero cancelar mi evento completo o algunos artículos indicando el motivo, para liberar lo que ya no necesito. (RF-84) Requiere: #6
13. Como usuario final, quiero decidir qué hacer cuando me cancelan o desplazan unidades (buscar un sustituto, continuar o cancelar), para no quedarme sin lo que necesito. (RF-47, RF-93) Requiere: #6. **Depende del backend**
14. Como usuario final, quiero escanear el QR de entrega, revisar la lista con los artículos excluidos y su motivo, y confirmar, aun con mala señal, para quedar responsable solo de lo que me entregaron. (RF-13 modificado, RF-14, RF-15, RNF-06, RNF-14) Requiere: #1
15. Como usuario final, quiero escanear el QR de devolución, para liberarme de la responsabilidad del equipo. (RF-19 modificado, RNF-14) Requiere: #14
16. Como usuario final, quiero ver en la campana mis avisos, saber cuántos no he leído y abrir el evento de cada uno, para enterarme de aprobaciones, cancelaciones, recordatorios y comprobantes. (RF-82, RF-96, RF-97, RF-42, RF-72, RF-94, RF-20, RF-95) Requiere: #1
17. Como usuario final, quiero recibir esos avisos como push con la app cerrada, para enterarme a tiempo. (RF-83) Requiere: #16
18. Como usuario final, quiero escribirle al encargado dentro de mi evento, para resolver dudas sin salir de la app. (RF-49) Requiere: #6. **Depende del backend** (hay que confirmar que lo que existe sirve).
19. Como usuario final, quiero ver mi nombre, correo y teléfono y editar mi teléfono, para mantener mis datos al día. (RF-07 modificado) Requiere: #1
20. Como usuario final, quiero cambiar mi contraseña desde mi perfil escribiendo la actual, y que se cierren mis demás sesiones, para mantener segura mi cuenta. (sin RF; `Movil.txt`) Requiere: #1. **Depende del backend**
21. Como usuario final, quiero consultar las preguntas frecuentes y el contacto de soporte, para resolver dudas por mi cuenta. (sin RF; `Movil.txt`) Requiere: #1. **Depende del backend**
22. Como usuario final, quiero indicar una sola vez el código de mi institución, para entrar siempre a la correcta. (sin RF; `Movil.txt`) **Preparada, sin integrar.** **Depende del backend**

## Pantallas de `Movil.txt` por historia

| Pantalla | Historias |
|---|---|
| Paso 1: código de institución | #22 |
| Paso 2: inicio de sesión | #1 (con enlaces a #4 y #5) |
| Crear cuenta | #4 |
| Mis eventos (vacío y con eventos) | #1, #6 |
| Catálogo de recursos | #7, #10 |
| Escanear QR | #14, #15 |
| Notificaciones | #16 |
| Perfil | #19, #3, #20, #21 |

Pantallas sin diseño en `Movil.txt` (se preguntan al refinar la historia, no se inventan):
- formulario del evento (#7)
- detalle del evento (#6)
- carrito (#8, #9)
- lista que aparece después de escanear (#14)
- restablecer contraseña (#5)
- cambiar contraseña (#20)
- ayuda y soporte (#21)
