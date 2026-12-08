/// Ayuda y soporte: la manda el servidor; la app no lleva textos de ayuda propios.
class Ayuda {
  const Ayuda({required this.preguntas, required this.contactos});

  /// [json] es la respuesta de `GET /ayuda`.
  factory Ayuda.fromJson(Map<String, dynamic> json) => Ayuda(
        preguntas: [
          for (final p in (json['preguntas'] as List).cast<Map<String, dynamic>>())
            Pregunta(pregunta: p['pregunta'] as String, respuesta: p['respuesta'] as String),
        ],
        contactos: [
          for (final c in (json['contactos'] as List).cast<Map<String, dynamic>>())
            Contacto(nombre: c['nombre'] as String, correo: c['email'] as String),
        ],
      );

  final List<Pregunta> preguntas;

  /// Administradores de la institución.
  final List<Contacto> contactos;
}

class Pregunta {
  const Pregunta({required this.pregunta, required this.respuesta});

  final String pregunta;
  final String respuesta;
}

class Contacto {
  const Contacto({required this.nombre, required this.correo});

  final String nombre;
  final String correo;
}
