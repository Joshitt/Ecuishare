import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../compartido/widgets/aviso_linea.dart';
import '../../../compartido/widgets/boton_app.dart';
import '../../../compartido/widgets/campo_texto_app.dart';
import '../../../compartido/widgets/estado_vacio.dart';
import '../../../compartido/widgets/etiqueta_entorno.dart';
import '../../../compartido/widgets/tarjeta_app.dart';
import '../../../nucleo/iconos.dart';
import '../../../nucleo/tema/colores.dart';
import '../../../nucleo/tema/dimensiones.dart';
import '../../../nucleo/textos.dart';

/// Pantalla de desarrollo (Fase 0): muestra todos los componentes estándar
/// con el tema actual. Si cambias `colores.dart`, aquí ves el efecto en todo.
/// Se reemplaza por el inicio de sesión cuando exista.
class PaginaVitrina extends StatelessWidget {
  const PaginaVitrina({super.key});

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    const separacion = SizedBox(height: Dimensiones.espacioL);
    const separacionCorta = SizedBox(height: Dimensiones.espacioS);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () {}, icon: const FaIcon(IconosApp.menu)),
        title: const Text(TextosApp.tituloVitrina),
        actions: [
          IconButton(onPressed: () {}, icon: const FaIcon(IconosApp.notificaciones)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Dimensiones.espacioM),
        children: [
          const EtiquetaEntorno(),
          separacion,

          Text('Tipografía', style: textos.headlineSmall),
          Text('Título de tarjeta (titleMedium)', style: textos.titleMedium),
          Text('Texto normal (bodyMedium)', style: textos.bodyMedium),
          Text('Texto secundario (bodySmall)', style: textos.bodySmall),
          separacion,

          Text('Colores', style: textos.titleMedium),
          separacionCorta,
          const Wrap(
            spacing: Dimensiones.espacioS,
            runSpacing: Dimensiones.espacioS,
            children: [
              _Muestra('primario', ColoresApp.primario),
              _Muestra('secundario', ColoresApp.secundario),
              _Muestra('acento', ColoresApp.acento),
              _Muestra('éxito', ColoresApp.exito),
              _Muestra('advertencia', ColoresApp.advertencia),
              _Muestra('error', ColoresApp.error),
            ],
          ),
          separacion,

          Text('Botones', style: textos.titleMedium),
          separacionCorta,
          BotonApp(texto: 'Primario', icono: IconosApp.nuevoEvento, alPresionar: () {}),
          separacionCorta,
          BotonApp(texto: 'Secundario', tipo: TipoBoton.secundario, alPresionar: () {}),
          separacionCorta,
          const BotonApp(texto: 'Cargando', cargando: true, alPresionar: null),
          BotonApp(texto: 'Botón de texto', tipo: TipoBoton.texto, alPresionar: () {}),
          separacion,

          Text('Campos', style: textos.titleMedium),
          separacionCorta,
          const CampoTextoApp(etiqueta: 'Correo institucional', icono: IconosApp.correo),
          separacionCorta,
          const CampoTextoApp(
            etiqueta: 'Contraseña',
            icono: IconosApp.contrasena,
            esContrasena: true,
          ),
          separacion,

          Text('Avisos', style: textos.titleMedium),
          separacionCorta,
          const AvisoLinea(mensaje: 'Solicitud enviada.', tipo: TipoAviso.exito),
          separacionCorta,
          const AvisoLinea(mensaje: 'Revisa las fechas del evento.', tipo: TipoAviso.advertencia),
          separacionCorta,
          const AvisoLinea(mensaje: 'Correo o contraseña incorrectos.'),
          separacion,

          Text('Tarjeta y estado vacío', style: textos.titleMedium),
          separacionCorta,
          const TarjetaApp(
            child: EstadoVacio(
              icono: IconosApp.misEventos,
              titulo: TextosApp.sinEventosTitulo,
              mensaje: TextosApp.sinEventosMensaje,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const FaIcon(IconosApp.agregar),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: FaIcon(IconosApp.misEventos), label: TextosApp.misEventos),
          NavigationDestination(icon: FaIcon(IconosApp.catalogo), label: TextosApp.recursos),
          NavigationDestination(icon: FaIcon(IconosApp.escanearQr), label: TextosApp.qr),
        ],
      ),
    );
  }
}

/// Círculo de color con su nombre, para ver la paleta.
class _Muestra extends StatelessWidget {
  const _Muestra(this.nombre, this.color);

  final String nombre;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(backgroundColor: color),
      label: Text(nombre),
    );
  }
}
