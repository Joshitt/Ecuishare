/// Textos fijos de la app. Centralizarlos evita mensajes distintos para lo
/// mismo y facilita corregir redacción u ortografía en un solo lugar.
abstract final class TextosApp {
  static const nombreApp = 'Ecuishare';

  // Generales
  static const reintentar = 'Reintentar';
  static const aceptar = 'Aceptar';
  static const cancelar = 'Cancelar';
  static const cargando = 'Cargando…';
  static const entorno = 'Entorno';
  static const funcionNoDisponible = 'Esta función no está disponible por ahora.';

  // Prueba de conexión (pantalla de desarrollo)
  static const probarConexion = 'Probar conexión con el servidor';
  static const conectado = 'Conectado al servidor';
  static const sinConexionServidor = 'No se pudo conectar al servidor';
  static const ayudaConexionLocal =
      'En local: levanta el backend y ejecuta "adb reverse tcp:8086 tcp:8086".';

  // Inicio de sesión (RF-04: un solo mensaje, sin revelar qué dato falló)
  static const correo = 'Correo';
  static const correoElectronico = 'Correo electrónico';
  static const sugerenciaContrasenaInicio = 'Introduce tu contraseña';
  static const contrasena = 'Contraseña';
  static const iniciarSesion = 'Iniciar sesión';
  static const bienvenida = 'Todo lo que necesitas, en un mismo lugar.';
  static const holaDeNuevo = 'Hola de nuevo';
  static const noTienesCuenta = '¿Aún no tienes cuenta?';
  static const subtituloInicio = 'Inicia sesión para acceder a tus eventos y encontrar los recursos que necesitas.';
  static const credencialesIncorrectas = 'Correo o contraseña incorrectos';
  static const demasiadosIntentos = 'Demasiados intentos. Inténtalo de nuevo en un momento.';
  static const errorConexion = 'No se pudo conectar. Revisa tu conexión e inténtalo de nuevo';

  // Restablecer contraseña (RF-05)
  static const olvidasteContrasena = '¿Olvidaste tu contraseña?';
  static const restablecerContrasena = 'Restablecer contraseña';
  static const enviarEnlace = 'Enviar enlace';
  // El mismo aviso exista o no la cuenta (RF-05).
  static const enlaceEnviado =
      'Si existe una cuenta activa y verificada con ese correo, recibirás un enlace para restablecer tu contraseña.';

  // Crear cuenta (RF-56; mensajes de Movil.txt)
  static const crearCuenta = 'Crear cuenta';
  static const volver = 'Volver';
  static const lema = 'EVENTOS & RECURSOS';
  static const nuevaCuenta = 'NUEVA CUENTA';
  static const creaTuCuenta = 'Crea tu cuenta';
  static const subtituloRegistro = 'Regístrate para gestionar tus eventos y reservar los recursos que necesitas.';
  static const yaTienesCuenta = '¿Ya tienes cuenta?';
  static const sugerenciaNombre = 'Tu nombre';
  static const sugerenciaApellidos = 'Tus apellidos';
  static const sugerenciaCorreo = 'tu@correo.com';
  static const sugerenciaContrasena = 'Crea una contraseña';
  static const sugerenciaConfirmacion = 'Repite tu contraseña';
  static const cuentaCreada =
      'Te enviamos un correo para confirmar tu cuenta. Después, el administrador de tu institución te asignará tu nivel.';
  static const nombre = 'Nombre';
  static const apellidos = 'Apellidos';
  static const telefonoOpcional = 'Teléfono (opcional)';
  static const confirmarContrasena = 'Confirmar contraseña';
  static const ayudaContrasena = 'De 8 a 20 caracteres, con una letra y un número.';
  static const aceptoTerminos = 'Acepto los Términos y condiciones y el Aviso de privacidad';
  static const errorNombre = 'Escribe tu nombre completo';
  static const errorCorreo = 'Escribe un correo válido';
  static const errorContrasena = 'Usa al menos 8 caracteres, con una letra y un número';
  static const errorConfirmacion = 'Las contraseñas no coinciden';
  static const correoNoDeInstitucion = 'Este correo no pertenece a tu institución';
  static const correoYaRegistrado = 'Este correo ya tiene una cuenta';

  // Navegación inferior
  static const misEventos = 'Mis eventos';
  static const notificaciones = 'Notificaciones';

  // Notificaciones (RF-82, Movil.txt)
  static const sinAvisosTitulo = 'Todo al día';
  static const sinAvisosMensaje = 'Aquí verás los avisos de tus eventos.';
  static const marcarLeidas = 'Marcar como leídas';
  static const sobretituloNotificaciones = 'NO TE PIERDAS NADA';
  static String nuevas(int cantidad) => cantidad == 1 ? '1 nueva' : '$cantidad nuevas';
  static String diaDeAviso(DateTime fecha, DateTime ahora) {
    final dias = DateTime.utc(ahora.year, ahora.month, ahora.day)
        .difference(DateTime.utc(fecha.year, fecha.month, fecha.day))
        .inDays;
    return switch (dias) {
      <= 0 => 'Hoy',
      1 => 'Ayer',
      _ => '${fecha.day} ${mesCorto(fecha)}',
    };
  }

  static String cuandoLlego(DateTime fecha, DateTime ahora) {
    final hace = ahora.difference(fecha);
    if (hace.inMinutes < 60) return 'Hace ${hace.isNegative ? 0 : hace.inMinutes} min';
    if (hace.inHours < 24) return 'Hace ${hace.inHours} h';
    return '${fecha.day} ${mesCorto(fecha)} · ${_hora(fecha)} h';
  }
  static const recursos = 'Recursos';
  static const qr = 'QR';

  // Mis eventos (RF-06: el saludo lleva el nombre en mayúsculas)
  static String saludo(String nombre) => '¡HOLA, ${nombre.toUpperCase()}!';

  static const subtituloMisEventos = 'Tu agenda, a un vistazo.';
  static String proximos(int total) => 'Próximos ($total)';
  static const pasados = 'Pasados';
  static const tuProximoEvento = 'Tu próximo evento';

  // Fechas de los eventos, p. ej. "Jue, 26 nov · 10:00–14:00" (Movil.txt)
  static const _dias = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
  static const _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

  static String mesCorto(DateTime fecha) => _meses[fecha.month - 1];

  static String _hora(DateTime f) => '${f.hour.toString().padLeft(2, '0')}:${f.minute.toString().padLeft(2, '0')}';

  static String fechaHora(DateTime f) => '${_dias[f.weekday - 1]}, ${f.day} ${mesCorto(f)} · ${_hora(f)}';

  static String horario(DateTime inicio, DateTime fin) {
    final mismoDia = inicio.year == fin.year && inicio.month == fin.month && inicio.day == fin.day;
    return mismoDia ? '${fechaHora(inicio)}–${_hora(fin)}' : '${fechaHora(inicio)} – ${fechaHora(fin)}';
  }

  // Estados de un evento (RF-43.1)
  static const estadoPendiente = 'Pendiente';
  static const estadoEnArbitraje = 'En arbitraje';
  static const estadoConfirmado = 'Confirmado';
  static const estadoEnPrestamo = 'En préstamo';
  static const estadoDevuelto = 'Devuelto';
  static const estadoCancelado = 'Cancelado';
  static const estadoRechazado = 'Rechazado';
  static const estadoExpirado = 'Expirado';
  static const estadoNoRecogido = 'No recogido';

  // Detalle de un evento (RF-43.3)
  static const detalleEvento = 'Detalle del evento';
  static const horarioEvento = 'Horario';
  static const lugarEvento = 'Lugar';
  static const recogida = 'Recogida';
  static const devolucion = 'Devolución';
  static const objetivo = 'Objetivo';
  static const justificacion = 'Justificación';
  static const loQuePediste = 'Lo que pediste';
  static const espacio = 'Espacio';
  static String motivoRechazo(String motivo) => 'Motivo: $motivo';

  // Cómo van las unidades de un artículo
  static String unidades(int total, String estado) => '$total ${total == 1 ? 'unidad' : 'unidades'} · $estado';
  static const unidadesPorAprobar = 'Por aprobar';
  static const unidadesReservado = 'Reservado';
  static const unidadesEnPrestamo = 'En préstamo';
  static const unidadesDevuelto = 'Devuelto';
  static const unidadesCancelado = 'Cancelado';
  static const unidadesRechazado = 'Rechazado';
  static const unidadesExpirado = 'Expirado';
  static const unidadesDesplazado = 'Cedido a otra solicitud con prioridad';
  static const unidadesCedido = 'Cedido por arbitraje';
  static const unidadesNoRecogido = 'No recogido';
  static const unidadesNoEntregado = 'No entregado';

  // Cancelar un evento o artículos (RF-84)
  static const cancelarEvento = 'Cancelar evento';
  static const cancelarArticulo = 'Cancelar artículo';
  static String cancelarDe(String articulo) => 'Cancelar $articulo';
  static const unidadesACancelar = 'Unidades a cancelar';
  static const cancelarUnaMas = 'Cancelar una más';
  static const cancelarUnaMenos = 'Cancelar una menos';
  static const motivoCancelacion = 'Motivo de la cancelación';
  static const avisoCancelaTodo = 'Es lo único que queda: se cancelará todo el evento.';
  static const avisoFalta = 'Falta poco para la recogida: si cancelas ahora quedará registrada una falta.';
  static const botonConfirmarCancelacion = 'Confirmar cancelación';
  static const eventoCancelado = 'Tu evento quedó cancelado';
  static const unidadesCanceladas = 'Se cancelaron las unidades elegidas';

  // Decidir cuando otro quita unidades (RF-47)
  static const teQuitaronUnidades = 'Te quitaron unidades de este evento';
  static String motivoDelCambio(String motivo) => 'Motivo: $motivo';
  static const sinRespuestaSeMantiene = 'Si no respondes antes de que empiece, el evento se queda con lo demás.';
  static const continuarConLoDemas = 'Continuar con lo demás';

  // Mis eventos vacío (Movil.txt)
  static const sinEventosTitulo = 'Tu agenda está por empezar';
  static const sinEventosPasados = 'Todavía no tienes eventos pasados';
  static const sinEventosMensaje = 'Crea tu primer evento presionando el botón de abajo';

  // Añadir evento (RF-37)
  static const anadirEvento = 'Añadir evento';
  static const nombreEvento = 'Nombre del evento';
  static const inicioEvento = 'Inicio del evento';
  static const finEvento = 'Fin del evento';
  static const continuar = 'Continuar';
  static const errorInicio = 'El inicio debe ser una fecha futura';
  static const errorFin = 'El fin debe ser posterior al inicio';
  static const errorRecogida = 'La recogida no puede ser después del inicio';
  static const errorDevolucion = 'La devolución no puede ser antes del fin';
  static const primeroFechas = 'Primero indica la recogida y la devolución';
  static const sinEspacios = 'No hay espacios disponibles entre la recogida y la devolución';
  static const intervaloRechazado = 'El servidor no admite ese intervalo. Revisa la recogida y la devolución';

  // Catálogo (Movil.txt)
  static const catalogoRecursos = 'Catálogo de recursos';
  static const todoATuAlcance = 'TODO A TU ALCANCE';
  static const subtituloCatalogo = 'Encuentra lo que necesita tu evento.';
  static const tipoEquipo = 'EQUIPO';
  static const tipoMaterial = 'MATERIAL';
  static String numeroInventario(String numero) => 'Inventario: $numero';
  static String disponibles(int total) => '$total ${total == 1 ? 'disponible' : 'disponibles'}';
  static const pedirUnaMas = 'Pedir una más';
  static const pedirUnaMenos = 'Pedir una menos';
  static const sinRecursos = 'No hay equipo ni material disponible entre la recogida y la devolución';
  static String pidesYHay(int pides, int hay) => 'Pides $pides, hay $hay';

  // Búsqueda y filtros del catálogo (RF-38.4; Movil.txt)
  static const buscarRecursos = 'Buscar recursos';
  static const filtroTodos = 'Todos';
  static const filtroEquipos = 'Equipos';
  static const filtroMaterial = 'Material';
  static const filtros = 'Filtros';
  static const filtrosActivos = 'Filtros activos';
  static const limpiarFiltros = 'Limpiar filtros';
  static const filtroArea = 'Área';
  static const filtroCategoria = 'Categoría';
  static const todasLasAreas = 'Todas las áreas';
  static const todasLasCategorias = 'Todas las categorías';
  static const sinResultados = 'No encontramos recursos con esos filtros';

  // Resumen y envío de la solicitud (RF-59)
  static const resumen = 'Resumen';
  static const soloEspacio = 'Solo el espacio, sin equipo ni material';
  static String cantidadUnidades(int total) => '$total ${total == 1 ? 'unidad' : 'unidades'}';
  static const confirmarSolicitud = 'Confirmar solicitud';

  /// RF-39: la [cantidad] solo se dice cuando el recurso viene de varias áreas.
  static String procedencia(String area, [int? cantidad]) =>
      cantidad == null ? 'Área: $area' : 'Área: $area · ${cantidadUnidades(cantidad)}';
  static const repartoPuedeCambiar = 'El reparto puede cambiar si alguien aparta unidades antes de que confirmes.';
  static const solicitudEnviada = 'Tu solicitud quedó pendiente de aprobación';

  // Cobertura parcial (RF-67)
  static String cubierto(String recurso, int cubiertas, int pedidas) => '$recurso: $cubiertas de $pedidas';
  static const continuarConDisponible = 'Continuar con lo disponible';
  static const cancelarSolicitud = 'Cancelar solicitud';
  static const confirmarCancelacion = '¿Seguro que quieres cancelar? Se borrará lo que capturaste.';
  static const espacioNoDisponible = 'El espacio ya no está disponible. Elige otro para continuar.';
  static const elegirOtroEspacio = 'Elegir otro espacio';

  // Solicitar por prioridad (RF-64, RF-92)
  static String porPrioridad(int total) => '$total por prioridad';
  static const porPrioridadEtiqueta = 'Por prioridad';
  static const avisoPrioridad = 'Se le quitarán unidades a otra persona. No se puede deshacer.';

  // Perfil (RF-08)
  static const perfil = 'Perfil';
  static const tuCuenta = 'TU CUENTA';
  static const subtituloPerfil = 'Gestiona tu información y preferencias.';
  static const eventosProximos = 'eventos próximos';
  static const avisosNuevos = 'avisos nuevos';
  static const sinDato = '–';
  static const informacionPersonal = 'Información personal';
  static const telefono = 'Teléfono';
  static const guardar = 'Guardar';
  static const telefonoGuardado = 'Teléfono actualizado.';
  static const contrasenaActual = 'Contraseña actual';
  static const contrasenaNueva = 'Contraseña nueva';
  static const cambiarContrasena = 'Cambiar contraseña';
  static const errorContrasenaActual = 'La contraseña actual no es correcta';
  static const contrasenaActualizada = 'Contraseña actualizada';
  static const otrasSesionesCerradas = 'Cerramos tu sesión en los demás dispositivos.';
  static const preguntasFrecuentes = 'Preguntas frecuentes';
  static const contacto = 'Contacto';
  static const sinContacto = 'Aún no hay un contacto registrado en tu institución.';
  static const copiarCorreo = 'Copiar correo';
  static const correoCopiado = 'Correo copiado.';
  static const seguridad = 'Seguridad y contraseña';
  static const ayudaSoporte = 'Ayuda y soporte';
  static const cerrarSesion = 'Cerrar sesión';
  static const confirmarCierreSesion = '¿Seguro que quieres cerrar sesión?';

  // Escanear QR (RF-13, RF-14, RF-19; Movil.txt)
  static const accesoRapido = 'ACCESO RÁPIDO';
  static const escanearQr = 'Escanear QR';
  static const colocaElQr = 'Coloca el QR dentro del marco';
  static const apuntaAlQr = 'Apunta al QR de tus equipos';
  static const loReconoceremos = 'Lo reconoceremos automáticamente para mostrarte la información.';
  static const codigoNoValido = 'Este código no es válido';
  static const linterna = 'Linterna';
  static const sinPermisoCamara = 'Permite el uso de la cámara para escanear el código.';
  static const abrirAjustes = 'Abrir ajustes';
  static const camaraNoDisponible = 'No se pudo abrir la cámara.';
  static const revisaLoQueRecibes = 'Revisa lo que recibes';
  static String recibes(int total) => 'Recibes ${cantidadUnidades(total)}';
  static const excluido = 'Excluido';
  static String noSeEntregan(int total) => 'No se entrega: ${cantidadUnidades(total)}';
  static String motivoExclusion(String motivo) => 'Motivo: $motivo';
  static const confirmarRecepcion = 'Confirmar recepción';
  static const escanearOtro = 'Escanear otro código';
  static const recepcionRegistrada = 'Recepción registrada';
  static const yaEnPrestamo = 'Lo que recibiste ya está en préstamo.';
  static const revisaLoQueDevuelves = 'Revisa lo que devuelves';
  static const condicionBien = 'Bien';
  static const condicionDanado = 'Dañado';
  static const condicionNoDevuelto = 'No devuelto';
  static String notaDevolucion(String nota) => 'Nota: $nota';
  static const confirmarDevolucion = 'Confirmar devolución';
  static const devolucionRegistrada = 'Devolución registrada';
  static const yaNoEnPrestamo = 'Lo que devolviste ya no está en préstamo.';
  static const pendienteDeEnviar = 'Quedó pendiente';
  static const confirmacionPendiente =
      'No se pudo enviar tu confirmación. La guardamos y se reintentará sin registrarse dos veces.';
  static const lecturaPendiente = 'No se pudo consultar el código. Lo guardamos para reintentarlo.';

  // Vitrina de estilos (pantalla de desarrollo)
  static const tituloVitrina = 'Vitrina de estilos';
}
