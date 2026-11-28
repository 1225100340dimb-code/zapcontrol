
import 'package:zapcontrol/models/usuarios.dart';

const List<Usuarios> usuariosData = [
  Usuarios(
    usuario: 'Perla',
    correo: '1225100343.pjmm@gmail.com',
    password: 'perlitaCrabs',
    nombre: 'Perla Joceline Martinez Meza',
    rol: 'Administrador',
    activo: true,
    ventasRegistradas: 12,
  ),

  Usuarios(
    idUsuario: 1,
    usuario: 'David',
    correo: '1225100340.dimb@gmail.com',
    password: '12345',
    nombre: 'David Isaac Mata Buenrostro',
    rol: 'Administrador',
    activo: true,
    ventasRegistradas: 0,
  ),

  Usuarios(
    usuario: 'Jimena',
    correo: '123456@gmail.com',
    password: '1234',
    nombre: 'Jimena Dávila Jimenez',
    rol: 'Gerente',
    activo: true,
    ventasRegistradas: 4,
  ),
];
