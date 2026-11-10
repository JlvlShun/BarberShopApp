import 'package:barbershop_app/core/errors/dominio_exception.dart';
import 'package:barbershop_app/features/catalogo/models/producto.dart';
import 'package:barbershop_app/features/catalogo/models/servicio.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum EstadoOrden { pendiente, pagada, anulada }

class Orden {
  final String id;
  final String? citaId;
  final String? barberoId;
  final String? nombreCliente;
  final List<ItemProducto> productos;
  final List<ItemServicio> servicios;
  final EstadoOrden estado;
  final DateTime fecha;

  int get totalProductos => productos.fold(0, (s, i) => s + i.subtotal);
  int get totalServicios => servicios.fold(0, (s, i) => s + i.precioAplicado);
  int get montoTotal => totalProductos + totalServicios;

  const Orden._({
    required this.id,
    required this.citaId,
    required this.barberoId,
    required this.nombreCliente,
    required this.servicios,
    required this.productos,
    required this.estado,
    required this.fecha,
  });

  factory Orden.crear({
    required String id,
    String? citaId,
    String? barberoId,
    String? nombreCliente,
    List<ItemProducto> productos = const [],
    List<ItemServicio> servicios = const [],
    DateTime? fecha,
  }) {
    _validar(productos, servicios, barberoId);
    return Orden._(
      id: id,
      citaId: citaId,
      barberoId: barberoId,
      nombreCliente: nombreCliente,
      productos: List.unmodifiable(productos),
      servicios: List.unmodifiable(servicios),
      estado: EstadoOrden.pendiente,
      fecha: fecha ?? DateTime.now(),
    );
  }

  static void _validar(
    List<ItemProducto> productos,
    List<ItemServicio> servicios,
    String? barberoId,
  ) {
    if (productos.isEmpty && servicios.isEmpty) {
      throw const DominioException(
        'La orden debe contener al menos un producto o un servicio',
      );
    }
    if (servicios.isNotEmpty && barberoId == null) {
      throw const DominioException(
        'La orden debe indicar el barbero que realizó el servicio',
      );
    }
  }

  factory Orden.fromMap(Map<String, dynamic> map, String id) {
    return Orden._(
      id: id,
      citaId: map['citaId'] as String?,
      barberoId: map['barberoId'] as String?,
      nombreCliente: map['nombreCliente'] as String?,
      productos: ((map['productos'] as List?) ?? [])
          .map((p) => ItemProducto.fromMap(Map<String, dynamic>.from(p as Map)))
          .toList(),
      servicios: ((map['servicios'] as List?) ?? [])
          .map((p) => ItemServicio.fromMap(Map<String, dynamic>.from(p as Map)))
          .toList(),
      estado: EstadoOrden.values.byName(map['estado'] as String),
      fecha: (map['fecha'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'citaId': citaId,
      'barberoId': barberoId,
      'nombreCliente': nombreCliente,
      'estado': estado.name,
      'fecha': Timestamp.fromDate(fecha),
      ...toMapItems(),
    };
  }

  Map<String, dynamic> toMapItems() {
    return {
      'productos': productos.map((p) => p.toMap()).toList(),
      'servicios': servicios.map((s) => s.toMap()).toList(),
      'totalServicios': totalServicios,
      'montoTotal': montoTotal,
    };
  }
}

class ItemProducto {
  final String productoId;
  final String nombre;
  final int cantidad;
  final int precioUnitario;

  int get subtotal => cantidad * precioUnitario;

  ItemProducto({
    required this.productoId,
    required this.nombre,
    required int cantidad,
    required int precioUnitario,
  }) : cantidad = validarPositivo(cantidad, 'La cantidad'),
       precioUnitario = validarPositivo(
         precioUnitario,
         'El precio del producto',
       );

  factory ItemProducto.fromCatalogo(Producto producto, {int cantidad = 1}) {
    return ItemProducto(
      productoId: producto.id,
      nombre: producto.nombre,
      cantidad: cantidad,
      precioUnitario: producto.precio,
    );
  }

  factory ItemProducto.fromMap(Map<String, dynamic> map) {
    return ItemProducto(
      productoId: map['productoId'] as String,
      nombre: map['nombre'] as String,
      cantidad: (map['cantidad'] as num).toInt(),
      precioUnitario: (map['precioUnitario'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productoId': productoId,
      'nombre': nombre,
      'cantidad': cantidad,
      'precioUnitario': precioUnitario,
    };
  }
}

class ItemServicio {
  final String servicioId;
  final String nombre;
  final int precioAplicado;

  ItemServicio({
    required this.servicioId,
    required this.nombre,
    required int precioAplicado,
  }) : precioAplicado = validarPositivo(
         precioAplicado,
         'El precio del servicio',
       );

  factory ItemServicio.fromCatalogo(Servicio servicio) {
    return ItemServicio(
      servicioId: servicio.id,
      nombre: servicio.nombre,
      precioAplicado: servicio.precio,
    );
  }

  factory ItemServicio.fromMap(Map<String, dynamic> map) {
    return ItemServicio(
      servicioId: map['servicioId'] as String,
      nombre: map['nombre'] as String,
      precioAplicado: (map['precioAplicado'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'servicioId': servicioId,
      'nombre': nombre,
      'precioAplicado': precioAplicado,
    };
  }
}
