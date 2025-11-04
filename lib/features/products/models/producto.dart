// lib/features/products/models/producto.dart
import 'lote.dart';

class Producto {
  final int? id;
  final String nombre;
  final String? descripcion;
  final int? idCategoria;
  final String? codigoInterno;
  final String? codigoBarras;
  final double? precioCosto;
  final double precioVenta;
  final int? stockMinimo;
  final String? unidadMedida;
  final bool activo;
  final DateTime? fechaCreacion;
  final DateTime? fechaActualizacion;

  final String? nombreCategoria;
  final List<Lote> lotes;
  final int? _stockActualDesdeConsulta;

  Producto({
    this.id,
    required this.nombre,
    this.descripcion,
    this.idCategoria,
    this.codigoInterno,
    this.codigoBarras,
    this.precioCosto,
    required this.precioVenta,
    this.stockMinimo,
    this.unidadMedida,
    this.activo = true,
    this.fechaCreacion,
    this.fechaActualizacion,
    this.nombreCategoria,
    this.lotes = const [],
    int? stockActualDesdeConsulta,
  }) : _stockActualDesdeConsulta = stockActualDesdeConsulta;

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria_id': idCategoria,
      'codigo_interno': codigoInterno,
      'codigo_barras': codigoBarras,
      'precio_costo': precioCosto,
      'precio_venta': precioVenta,
      'stock_minimo': stockMinimo,
      'unidad_medida': unidadMedida,
      'activo': activo ? 1 : 0,
      'fecha_creacion': fechaCreacion?.toIso8601String(),
      'fecha_actualizacion': fechaActualizacion?.toIso8601String(),
    };
  }

  factory Producto.desdeMapa(Map<String, dynamic> mapa) {
    return Producto(
      id: mapa['id'],
      nombre: mapa['nombre'] ?? '',
      descripcion: mapa['descripcion'],
      idCategoria: mapa['categoria_id'],
      codigoInterno: mapa['codigo_interno'],
      codigoBarras: mapa['codigo_barras'],
      precioCosto: mapa['precio_costo'] != null
          ? (mapa['precio_costo'] as num).toDouble()
          : null,
      precioVenta: (mapa['precio_venta'] ?? 0).toDouble(),
      stockMinimo: mapa['stock_minimo'],
      unidadMedida: mapa['unidad_medida'],
      activo: mapa['activo'] == 1,
      fechaCreacion: mapa['fecha_creacion'] != null
          ? DateTime.parse(mapa['fecha_creacion'])
          : null,
      fechaActualizacion: mapa['fecha_actualizacion'] != null
          ? DateTime.parse(mapa['fecha_actualizacion'])
          : null,
      nombreCategoria: mapa['categoria_nombre'],
      stockActualDesdeConsulta: mapa['stock_actual'] != null
          ? (mapa['stock_actual'] as num).toInt()
          : null,
    );
  }

  int get stockActual {
    if (_stockActualDesdeConsulta != null) {
      return _stockActualDesdeConsulta!;
    }

    if (lotes.isEmpty) return 0;

    return lotes
        .where((lote) => lote.activo)
        .fold(0, (suma, lote) => suma + lote.cantidadActual);
  }

  Producto copiarCon({
    int? id,
    String? nombre,
    String? descripcion,
    int? idCategoria,
    String? codigoInterno,
    String? codigoBarras,
    double? precioCosto,
    double? precioVenta,
    int? stockMinimo,
    String? unidadMedida,
    bool? activo,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
    String? nombreCategoria,
    List<Lote>? lotes,
    int? stockActualDesdeConsulta,
  }) {
    return Producto(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      idCategoria: idCategoria ?? this.idCategoria,
      codigoInterno: codigoInterno ?? this.codigoInterno,
      codigoBarras: codigoBarras ?? this.codigoBarras,
      precioCosto: precioCosto ?? this.precioCosto,
      precioVenta: precioVenta ?? this.precioVenta,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      unidadMedida: unidadMedida ?? this.unidadMedida,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      nombreCategoria: nombreCategoria ?? this.nombreCategoria,
      lotes: lotes ?? this.lotes,
      stockActualDesdeConsulta:
          stockActualDesdeConsulta ?? this._stockActualDesdeConsulta,
    );
  }

  @override
  String toString() {
    return 'Producto{id: $id, nombre: $nombre, precioVenta: $precioVenta, stockActual: $stockActual}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Producto && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
