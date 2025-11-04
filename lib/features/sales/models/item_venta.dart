// lib/features/sales/models/item_venta.dart
import '../../products/models/producto.dart';
import '../../../features/products/models/lote.dart';

class ItemVenta {
  final Producto producto;
  final Lote? lote;
  final double cantidad;
  final double precioUnitario;
  final double descuentoItem;

  const ItemVenta({
    required this.producto,
    this.lote,
    required this.cantidad,
    required this.precioUnitario,
    this.descuentoItem = 0.0,
  });

  double get subtotal => (cantidad * precioUnitario) - descuentoItem;
  double get precioTotal => subtotal;

  String get cantidadParaMostrar {
    return cantidad.toStringAsFixed(cantidad.truncateToDouble() == cantidad ? 0 : 2);
  }

  String get precioParaMostrar {
    return precioUnitario.toStringAsFixed(2);
  }

  String get subtotalParaMostrar {
    return subtotal.toStringAsFixed(2);
  }

  bool get tieneDescuento => descuentoItem > 0;

  bool get esValido => cantidad > 0 && precioUnitario > 0;
  bool get tieneSuficienteStock {
    if (lote != null) {
      return lote!.cantidadActual >= cantidad;
    }
    return producto.stockActual >= cantidad;
  }

  ItemVenta copiarCon({
    Producto? producto,
    Lote? lote,
    double? cantidad,
    double? precioUnitario,
    double? descuentoItem,
  }) {
    return ItemVenta(
      producto: producto ?? this.producto,
      lote: lote ?? this.lote,
      cantidad: cantidad ?? this.cantidad,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      descuentoItem: descuentoItem ?? this.descuentoItem,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItemVenta &&
        other.producto.id == producto.id &&
        other.lote?.id == lote?.id;
  }

  @override
  int get hashCode {
    return producto.id.hashCode ^ (lote?.id.hashCode ?? 0);
  }

  @override
  String toString() {
    return 'ItemVenta(producto: ${producto.nombre}, cantidad: $cantidad, precio: $precioUnitario)';
  }
}