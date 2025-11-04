// lib/features/inventory/models/movimiento_inventario.dart
enum TipoMovimiento {
  entrada,
  salida,
  ajuste,
  vencimiento,
  devolucion,
}

class MovimientoInventario {
  final int? id;
  final int idProducto;
  final int? idLote;
  final TipoMovimiento tipoMovimiento;
  final int cantidad;
  final String motivo;
  final String? observaciones;
  final DateTime fechaMovimiento;
  final int? idUsuario;

  final String? nombreProducto;
  final String? numeroLote;
  final String? codigoLoteInterno;

  MovimientoInventario({
    this.id,
    required this.idProducto,
    this.idLote,
    required this.tipoMovimiento,
    required this.cantidad,
    required this.motivo,
    this.observaciones,
    DateTime? fechaMovimiento,
    this.idUsuario,
    this.nombreProducto,
    this.numeroLote,
    this.codigoLoteInterno,
  }) : fechaMovimiento = fechaMovimiento ?? DateTime.now();

  factory MovimientoInventario.crear({
    required int idProducto,
    int? idLote,
    required TipoMovimiento tipoMovimiento,
    required int cantidad,
    required String motivo,
    String? observaciones,
    int? idUsuario,
  }) {
    return MovimientoInventario(
      idProducto: idProducto,
      idLote: idLote,
      tipoMovimiento: tipoMovimiento,
      cantidad: cantidad,
      motivo: motivo,
      observaciones: observaciones,
      idUsuario: idUsuario,
    );
  }

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'producto_id': idProducto,
      'lote_id': idLote,
      'tipo_movimiento': tipoMovimiento.name,
      'cantidad': cantidad,
      'motivo': motivo,
      'observaciones': observaciones,
      'fecha_movimiento': fechaMovimiento.toIso8601String(),
      'usuario_id': idUsuario,
    };
  }

  factory MovimientoInventario.desdeMapa(Map<String, dynamic> mapa) {
    return MovimientoInventario(
      id: mapa['id'],
      idProducto: mapa['producto_id'] ?? 0,
      idLote: mapa['lote_id'],
      tipoMovimiento: TipoMovimiento.values.firstWhere(
        (e) => e.name == mapa['tipo_movimiento'],
        orElse: () => TipoMovimiento.ajuste,
      ),
      cantidad: mapa['cantidad'] ?? 0,
      motivo: mapa['motivo'] ?? '',
      observaciones: mapa['observaciones'],
      fechaMovimiento: mapa['fecha_movimiento'] != null
          ? DateTime.parse(mapa['fecha_movimiento'])
          : DateTime.now(),
      idUsuario: mapa['usuario_id'],
      nombreProducto: mapa['producto_nombre'],
      numeroLote: mapa['numero_lote'],
      codigoLoteInterno: mapa['codigo_lote_interno'],
    );
  }

  MovimientoInventario copiarCon({
    int? id,
    int? idProducto,
    int? idLote,
    TipoMovimiento? tipoMovimiento,
    int? cantidad,
    String? motivo,
    String? observaciones,
    DateTime? fechaMovimiento,
    int? idUsuario,
    String? nombreProducto,
    String? numeroLote,
    String? codigoLoteInterno,
  }) {
    return MovimientoInventario(
      id: id ?? this.id,
      idProducto: idProducto ?? this.idProducto,
      idLote: idLote ?? this.idLote,
      tipoMovimiento: tipoMovimiento ?? this.tipoMovimiento,
      cantidad: cantidad ?? this.cantidad,
      motivo: motivo ?? this.motivo,
      observaciones: observaciones ?? this.observaciones,
      fechaMovimiento: fechaMovimiento ?? this.fechaMovimiento,
      idUsuario: idUsuario ?? this.idUsuario,
      nombreProducto: nombreProducto ?? this.nombreProducto,
      numeroLote: numeroLote ?? this.numeroLote,
      codigoLoteInterno: codigoLoteInterno ?? this.codigoLoteInterno,
    );
  }

  String get textoTipoMovimiento {
    switch (tipoMovimiento) {
      case TipoMovimiento.entrada:
        return 'Entrada';
      case TipoMovimiento.salida:
        return 'Salida';
      case TipoMovimiento.ajuste:
        return 'Ajuste';
      case TipoMovimiento.vencimiento:
        return 'Vencimiento';
      case TipoMovimiento.devolucion:
        return 'Devolución';
    }
  }

  String get iconoTipoMovimiento {
    switch (tipoMovimiento) {
      case TipoMovimiento.entrada:
        return '📦';
      case TipoMovimiento.salida:
        return '📤';
      case TipoMovimiento.ajuste:
        return '⚖️';
      case TipoMovimiento.vencimiento:
        return '⚠️';
      case TipoMovimiento.devolucion:
        return '↩️';
    }
  }

  String get colorTipoMovimiento {
    switch (tipoMovimiento) {
      case TipoMovimiento.entrada:
        return 'exitoso';
      case TipoMovimiento.salida:
        return 'informacion';
      case TipoMovimiento.ajuste:
        return 'advertencia';
      case TipoMovimiento.vencimiento:
        return 'error';
      case TipoMovimiento.devolucion:
        return 'secundario';
    }
  }

  bool get esEntrada => tipoMovimiento == TipoMovimiento.entrada;
  bool get esSalida => tipoMovimiento == TipoMovimiento.salida;
  bool get esAjuste => tipoMovimiento == TipoMovimiento.ajuste;
  bool get esVencimiento => tipoMovimiento == TipoMovimiento.vencimiento;
  bool get esDevolucion => tipoMovimiento == TipoMovimiento.devolucion;

  bool get afectaStock {
    switch (tipoMovimiento) {
      case TipoMovimiento.entrada:
      case TipoMovimiento.devolucion:
        return true;
      case TipoMovimiento.salida:
      case TipoMovimiento.vencimiento:
        return true;
      case TipoMovimiento.ajuste:
        return true;
    }
  }

  int get impactoEnStock {
    switch (tipoMovimiento) {
      case TipoMovimiento.entrada:
      case TipoMovimiento.devolucion:
        return cantidad;
      case TipoMovimiento.salida:
      case TipoMovimiento.vencimiento:
        return -cantidad;
      case TipoMovimiento.ajuste:
        return cantidad;
    }
  }

  String get fechaFormateada {
    return '${fechaMovimiento.day.toString().padLeft(2, '0')}/'
        '${fechaMovimiento.month.toString().padLeft(2, '0')}/'
        '${fechaMovimiento.year}';
  }

  String get fechaConHora {
    return '${fechaFormateada} ${fechaMovimiento.hour.toString().padLeft(2, '0')}:'
        '${fechaMovimiento.minute.toString().padLeft(2, '0')}';
  }

  String get resumen {
    final producto = nombreProducto ?? 'Producto #$idProducto';
    final lote = numeroLote != null ? ' (Lote: $numeroLote)' : '';
    return '$textoTipoMovimiento: $cantidad unidades - $producto$lote';
  }

  bool get tieneObservaciones =>
      observaciones != null && observaciones!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovimientoInventario &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'MovimientoInventario{id: $id, tipo: $tipoMovimiento, cantidad: $cantidad, fecha: $fechaFormateada}';
  }
}
