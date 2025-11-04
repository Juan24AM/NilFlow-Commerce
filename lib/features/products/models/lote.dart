// lib/features/products/models/lote.dart
class Lote {
  final int? id;
  final int idProducto;
  final String? numeroLote;
  final String? codigoLoteInterno;
  final DateTime? fechaVencimiento;
  final DateTime? fechaIngreso;
  final int cantidadInicial;
  final int cantidadActual;
  final double? precioCosto;
  final bool activo;
  final String? observaciones;

  final String? nombreProducto;
  final double? precioReferenciaProducto;

  Lote({
    this.id,
    required this.idProducto,
    this.numeroLote,
    this.codigoLoteInterno,
    this.fechaVencimiento,
    DateTime? fechaIngreso,
    required this.cantidadInicial,
    required this.cantidadActual,
    this.precioCosto,
    this.activo = true,
    this.observaciones,
    this.nombreProducto,
    this.precioReferenciaProducto,
  }) : fechaIngreso = fechaIngreso ?? DateTime.now();

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'producto_id': idProducto,
      'numero_lote': numeroLote,
      'codigo_lote_interno': codigoLoteInterno,
      'fecha_vencimiento': fechaVencimiento?.toIso8601String(),
      'fecha_ingreso': fechaIngreso?.toIso8601String(),
      'cantidad_inicial': cantidadInicial,
      'cantidad_actual': cantidadActual,
      'precio_costo': precioCosto,
      'activo': activo ? 1 : 0,
      'observaciones': observaciones,
    };
  }

  factory Lote.desdeMapa(Map<String, dynamic> mapa) {
    return Lote(
      id: mapa['id'],
      idProducto: mapa['producto_id'] ?? 0,
      numeroLote: mapa['numero_lote'],
      codigoLoteInterno: mapa['codigo_lote_interno'],
      fechaVencimiento: mapa['fecha_vencimiento'] != null
          ? DateTime.parse(mapa['fecha_vencimiento'])
          : null,
      fechaIngreso: mapa['fecha_ingreso'] != null
          ? DateTime.parse(mapa['fecha_ingreso'])
          : DateTime.now(),
      cantidadInicial: mapa['cantidad_inicial'] ?? 0,
      cantidadActual: mapa['cantidad_actual'] ?? 0,
      precioCosto: mapa['precio_costo'] != null
          ? (mapa['precio_costo'] as num).toDouble()
          : null,
      activo: mapa['activo'] == 1,
      observaciones: mapa['observaciones'] ?? mapa['notas'],
      nombreProducto: mapa['producto_nombre'],
      precioReferenciaProducto: mapa['precio_venta'] != null
          ? (mapa['precio_venta'] as num).toDouble()
          : null,
    );
  }

  bool get tieneStock => cantidadActual > 0;
  bool get estaVencido =>
      fechaVencimiento != null && DateTime.now().isAfter(fechaVencimiento!);
  bool get proximoAVencer =>
      fechaVencimiento != null &&
      fechaVencimiento!.difference(DateTime.now()).inDays <= 7 &&
      cantidadActual > 0;
  int get diasParaVencer => fechaVencimiento != null
      ? fechaVencimiento!.difference(DateTime.now()).inDays
      : -1;

  Lote copiarCon({
    int? id,
    int? idProducto,
    String? numeroLote,
    String? codigoLoteInterno,
    DateTime? fechaVencimiento,
    DateTime? fechaIngreso,
    int? cantidadInicial,
    int? cantidadActual,
    double? precioCosto,
    bool? activo,
    String? observaciones,
    String? nombreProducto,
    double? precioReferenciaProducto,
  }) {
    return Lote(
      id: id ?? this.id,
      idProducto: idProducto ?? this.idProducto,
      numeroLote: numeroLote ?? this.numeroLote,
      codigoLoteInterno: codigoLoteInterno ?? this.codigoLoteInterno,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      fechaIngreso: fechaIngreso ?? this.fechaIngreso,
      cantidadInicial: cantidadInicial ?? this.cantidadInicial,
      cantidadActual: cantidadActual ?? this.cantidadActual,
      precioCosto: precioCosto ?? this.precioCosto,
      activo: activo ?? this.activo,
      observaciones: observaciones ?? this.observaciones,
      nombreProducto: nombreProducto ?? this.nombreProducto,
      precioReferenciaProducto:
          precioReferenciaProducto ?? this.precioReferenciaProducto,
    );
  }

  @override
  String toString() {
    return 'Lote{id: $id, idProducto: $idProducto, cantidadActual: $cantidadActual, numeroLote: $numeroLote}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Lote && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
