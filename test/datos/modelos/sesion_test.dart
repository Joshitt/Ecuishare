import 'package:app/datos/modelos/sesion.dart';
import 'package:flutter_test/flutter_test.dart';

// Respuestas reales de `POST /auth/login` y `GET /auth/perfil` (backend local, 06/12/2026).
const _login = <String, dynamic>{
  'data': {
    'access_token': '35|acceso',
    'refresh_token': '36|renovacion',
    'token_type': 'Bearer',
    'access_expires_at': '2026-12-06T14:25:49Z',
    'refresh_expires_at': '2027-01-05T14:10:49Z',
    'usuario': {'id': 4, 'rol': 'usuario_final', 'institucion_id': 1},
  },
};

const _perfil = <String, dynamic>{
  'usuario': {
    'usuario_id': 4,
    'nombre': 'Usuario',
    'apellidos': 'Alfa',
    'email': 'usuario@alfa.ecuishare-demo.test',
    'telefono': '',
    'nivel': 2,
  },
};

void main() {
  test('con la respuesta de login y la de perfil se obtiene la sesión con el nombre', () {
    final sesion = Sesion.fromJson(login: _login, perfil: _perfil);

    expect(sesion.nombre, 'Usuario');
    expect(sesion.tokenAcceso, '35|acceso');
    expect(sesion.tokenRenovacion, '36|renovacion');
  });
}
