import 'package:material_ui/material_ui.dart';

/// ETAPA 1 - Paleta de colores "negro + azul niebla" basada en el Mockup.
class AppColors {
  AppColors._();

  // Superficies
  static const Color fondo = Color(0xFF0D0E10);
  static const Color superficieApagada = Color(0xFF121518);
  static const Color tarjeta = Color(0xFF1B1E22);
  static const Color campoTexto = Color(0xFF252A30);
  static const Color tarjetaDestacada = Color(0xFF33404A);
  static const Color rellenoSeleccionado = Color(0xFF394651);
  static const Color velo = Color(0xBF060709);

  // Texto
  static const Color textoPrincipal = Color(0xFFE7E8E6);
  static const Color textoEtiqueta = Color(0xFFBFC6CC);
  static const Color textoSecundario = Color(0xFFB0B8BF);
  static const Color textoApagado = Color(0xFF939FA8);
  static const Color textoTenue = Color(0xFF85919A);

  // Acento y botón principal
  static const Color acento = Color(0xFFA9BBCF);
  static const Color acentoClaro = Color(0xFFC9D5E2);
  static const Color botonPrincipal = Color(0xFFE7E8E6);
  static const Color textoBotonPrincipal = Color(0xFF0D0E10);

  // Bordes
  static const Color bordeSuave = Color(0x14E7E8E6);
  static const Color bordeTarjeta = Color(0x1FE7E8E6);
  static const Color bordeCampo = Color(0x24E7E8E6);
  static const Color bordeActivo = acento;

  // Estados de cita (EstadoCita: completada, pendiente, cancelada)
  static const Color completada = Color(0xFF0CA30C);
  static const Color textoCompletada = Color(0xFF6FDB6F);
  static const Color fondoCompletada = Color(0x240CA30C);

  static const Color pendiente = Color(0xFF939FA8);
  static const Color textoPendiente = Color(0xFFBFC6CC);
  static const Color fondoPendiente = Color(0xFF252A30);

  static const Color cancelada = Color(0xFFD03B3B);
  static const Color textoCancelada = Color(0xFFF0A3A3);
  static const Color fondoCancelada = Color(0x29D03B3B);

  // Avisos (solapamiento, monto inválido, orden pendiente)
  static const Color aviso = Color(0xFFFAB219);
  static const Color textoAviso = Color(0xFFE8CE95);
  static const Color fondoAviso = Color(0x24FAB219);

  // Métodos de pago (MetodoPago: efectivo, transferencia, debito)
  static const Color efectivo = Color(0xFF199E70);
  static const Color transferencia = Color(0xFFD95926);
  static const Color debito = Color(0xFF3987E5);
}