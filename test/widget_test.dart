import 'package:flutter_test/flutter_test.dart';
import 'package:paqueteria_moreno/modelos/kardex_modelo.dart';
import 'package:paqueteria_moreno/modelos/usuario_modelo.dart';

void main() {
  test('UsuarioModelo convierte correctamente desde JSON', () {
    final Map<String, dynamic> datosJson = {
      'id': 2,
      'user': 'cmendoza',
      'nombre': 'Carlos Mendoza',
      'email': 'operador@moreno.com',
      'id_rol': 3,
      'nombre_rol': 'Operador',
      'id_sucursal': 1,
      'nombre_sucursal': 'CEDIS Guadalajara',
      'activo': true,
      'id_usuario_registro': 1,
      'fecha_registro': '2026-12-23T08:05:00Z',
    };

    final UsuarioModelo usuario = UsuarioModelo.fromJson(datosJson);

    expect(usuario.id, 2);
    expect(usuario.usuario, 'cmendoza');
    expect(usuario.nombreRol, 'Operador');
    expect(usuario.nombreSucursal, 'CEDIS Guadalajara');
  });

  test('KardexModelo convierte correctamente desde JSON con incidencias anidadas', () {
    final Map<String, dynamic> datosKardex = {
      'id': 103,
      'folio': 'PM-2026-0103',
      'id_cliente': 1,
      'nombre_cliente': 'Refacciones del Norte',
      'id_sucursal': 1,
      'nombre_sucursal': 'CEDIS Guadalajara',
      'tipo_movimiento': 'Entrada',
      'id_tipo_unidad': 2,
      'nombre_tipo_unidad': 'Caja',
      'cantidad': 6,
      'transportista': 'Fletes Pacífico',
      'anden': 'Patio Norte',
      'estatus': 'Con incidencia',
      'latitud': 20.66012,
      'longitud': -103.35021,
      'foto_url': '',
      'observaciones': 'Daño en empaque',
      'id_usuario': 2,
      'nombre_usuario': 'Carlos Mendoza',
      'total_incidencias': 1,
      'incidencias': [
        {
          'id': 1,
          'id_kardex': 103,
          'id_tipo_incidencia': 1,
          'nombre_tipo_incidencia': 'Daño físico',
          'observaciones': 'Caja lateral golpeada',
          'foto': '',
          'latitud': 20.66012,
          'longitud': -103.35021,
          'id_usuario': 2,
          'nombre_usuario': 'Carlos Mendoza',
          'fecha_registro': '2026-12-23T09:45:00Z',
          'fecha_edicion': null,
        },
      ],
      'fecha_registro': '2026-12-23T09:40:00Z',
      'fecha_actualizacion': '2026-12-23T09:45:00Z',
    };

    final KardexModelo kardex = KardexModelo.fromJson(datosKardex);

    expect(kardex.folio, 'PM-2026-0103');
    expect(kardex.nombreTipoUnidad, 'Caja');
    expect(kardex.cantidad, 6);
    expect(kardex.incidencias.length, 1);
    expect(kardex.incidencias[0].nombreTipoIncidencia, 'Daño físico');
  });
}
