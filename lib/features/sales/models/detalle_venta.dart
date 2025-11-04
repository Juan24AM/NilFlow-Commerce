// lib/features/sales/models/detalle_venta.dart
import '../../products/models/producto.dart';
import '../../../features/products/models/lote.dart';

class DetalleVenta {
  final int? id;
  final int ventaId;
  final int productoId;
  final int? loteId;
  final double cantidad;
  final double precioUnitario;
  final double descuentoItem;
  final double subtotalItem;

  final Producto? producto;
  final Lote? lote;

  const DetalleVenta({
    this.id,
    required this.ventaId,
    required this.productoId,
    this.loteId,
    required this.cantidad,
    required this.precioUnitario,
    this.descuentoItem = 0.0,
    required this.subtotalItem,
    this.producto,
    this.lote,
  });

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'venta_id': ventaId,
      'producto_id': productoId,
      'lote_id': loteId,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'descuento_item': descuentoItem,
      'subtotal_item': subtotalItem,
    };
  }

  static DetalleVenta desdeMapa(Map<String, dynamic> mapa,
      {Producto? producto, Lote? lote}) {
    return DetalleVenta(
      id: mapa['id']?.toInt(),
      ventaId: mapa['venta_id']?.toInt() ?? 0,
      productoId: mapa['producto_id']?.toInt() ?? 0,
      loteId: mapa['lote_id']?.toInt(),
      cantidad: mapa['cantidad']?.toDouble() ?? 0.0,
      precioUnitario: mapa['precio_unitario']?.toDouble() ?? 0.0,
      descuentoItem: mapa['descuento_item']?.toDouble() ?? 0.0,
      subtotalItem: mapa['subtotal_item']?.toDouble() ?? 0.0,
      producto: producto,
      lote: lote,
    );
  }

  DetalleVenta copiarCon({
    int? id,
    int? ventaId,
    int? productoId,
    int? loteId,
    double? cantidad,
    double? precioUnitario,
    double? descuentoItem,
    double? subtotalItem,
    Producto? producto,
    Lote? lote,
  }) {
    return DetalleVenta(
      id: id ?? this.id,
      ventaId: ventaId ?? this.ventaId,
      productoId: productoId ?? this.productoId,
      loteId: loteId ?? this.loteId,
      cantidad: cantidad ?? this.cantidad,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      descuentoItem: descuentoItem ?? this.descuentoItem,
      subtotalItem: subtotalItem ?? this.subtotalItem,
      producto: producto ?? this.producto,
      lote: lote ?? this.lote,
    );
  }

  double get precioTotal => subtotalItem;
  String get nombreProducto => producto?.nombre ?? 'Producto #$productoId';
  String get cantidadParaMostrar =>
      '${cantidad.toStringAsFixed(cantidad.truncateToDouble() == cantidad ? 0 : 2)}';
}
