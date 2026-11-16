import 'package:material_ui/material_ui.dart';

class Colors {
  //Superficies
  static const Color fondo = Color(0xFF0D0E10);
  static const Color superficieApagada = Color(0xFF121518);

  //Barra inferior y filas canceladas o inactivas
  static const Color tarjeta = Color(0xFF1b1E22);
  static const Color campoTexto = Color(0xFF252A30);
  static const Color tarjetaDestacada = Color(0xFF33404A);

  //La tarjeta de la cifra grande de la caja
  static const Color rellenoSeleccionado = Color(0xFF394651);

  //Solo relleno, nunca texto
  static const Color velo = Color(0xBF060709);
  
  //Texto
  static const Color textoPrincipal = Color(0xFFE7E8E6);
  static const Color textoApagado = Color(0xFF939FA8);
  static const Color textoTenue = Color(0xFF85919A);

  //Acento y boton principal
  static const Color acento = Color(0xFFA9BBCF);
  static const Color acentoClaro = Color(0xFFC9D5E2);
  static const Color botonPrincipal = Color(0xFFE7E8E6);
  static const Color textoBotonPrincipal = Color(0xFF0D0E10);

  //Bordes: blanco humo con transparencia
  static const Color bordeSuave = Color(0x14E7E8E6);

  //separadores de barra superior en la barra inferior
  static const Color bordeTarjeta = Color(0x1FE7E8E6);
  static const Color bordeCampo = Color(0x24E7E8E6);
  static const Color bordeActivo = acento;

  //Estado de la cita: el punto lleva el color fuerte y la etiqueta el claro
  static const Color realizado = Color(0xFF0CA30C);
  static const Color textoRealizado = Color(0xFF6FDB6F);
  static const Color pendiente = Color(0xFF939FA8);

  // neutro a propósito: en el Mockup lo pendiente no lleva color
  static const Color textoPendiente = Color(0xFFBFC6CC);
  static const Color fondoPendiente = Color(0xFF252A30);
  static const Color cancelado = Color(0xFFD03B3B);
  static const Color textoCancelado = Color(0xFFF0A3A3);
  static const Color fondoCancelado = Color(0x29D03B3B);

  //Avisos /choque de horario, sin conexion
  static const Color aviso = Color(0xFFFAB219);
  static const Color textoAviso = Color(0xFFE8CE95);

  // Métodos de pago: los únicos colores saturados de la app
  static const Color efectivo = Color(0xFF199E70);
  static const Color transferencia = Color(0xFFD95926);
  static const Color debito = Color(0xFF3987E5);
}

