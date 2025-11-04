import 'metodo_pago.dart';

class Venta {
  final int? id;
  final String numeroVenta;
  final DateTime fechaVenta;
  final double subtotal;
  final double descuento;
  final double impuestos;
  final double total;
  final MetodoPago metodoPago;
  final String? rutaComprobantePago;
  final String? cliente;
  final String vendedor;
  final bool reciboEnviado;
  final bool estaActivo;
  final DateTime fechaCreacion;

  const Venta({
    this.id,
    required this.numeroVenta,
    required this.fechaVenta,
    required this.subtotal,
    this.descuento = 0.0,
    this.impuestos = 0.0,
    required this.total,
    required this.metodoPago,
    this.rutaComprobantePago,
    this.cliente,
    this.vendedor = 'Usuario',
    this.reciboEnviado = false,
    this.estaActivo = true,
    required this.fechaCreacion,
  });

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'numero_venta': numeroVenta,
      'fecha_venta': fechaVenta.toIso8601String(),
      'subtotal': subtotal,
      'descuento': descuento,
      'impuestos': impuestos,
      'total': total,
      'metodo_pago': metodoPago.valor,
      'comprobante_foto': rutaComprobantePago,
      'cliente': cliente,
      'vendedor': vendedor,
      'recibo_enviado': reciboEnviado ? 1 : 0,
      'activo': estaActivo ? 1 : 0,
      'fecha_creacion': fechaCreacion.toIso8601String(),
    };
  }

  static Venta desdeMapa(Map<String, dynamic> mapa) {
    return Venta(
      id: mapa['id']?.toInt(),
      numeroVenta: mapa['numero_venta'] ?? '',
      fechaVenta: DateTime.parse(mapa['fecha_venta']),
      subtotal: mapa['subtotal']?.toDouble() ?? 0.0,
      descuento: mapa['descuento']?.toDouble() ?? 0.0,
      impuestos: mapa['impuestos']?.toDouble() ?? 0.0,
      total: mapa['total']?.toDouble() ?? 0.0,
      metodoPago: MetodoPago.desdeTexto(mapa['metodo_pago'] ?? 'efectivo'),
      rutaComprobantePago: mapa['comprobante_foto'],
      cliente: mapa['cliente'],
      vendedor: mapa['vendedor'] ?? 'Usuario',
      reciboEnviado: (mapa['recibo_enviado'] ?? 0) == 1,
      estaActivo: (mapa['activo'] ?? 1) == 1,
      fechaCreacion: DateTime.parse(mapa['fecha_creacion']),
    );
  }

  Venta copiarCon({
    int? id,
    String? numeroVenta,
    DateTime? fechaVenta,
    double? subtotal,
    double? descuento,
    double? impuestos,
    double? total,
    MetodoPago? metodoPago,
    String? rutaComprobantePago,
    String? cliente,
    String? vendedor,
    bool? reciboEnviado,
    bool? estaActivo,
    DateTime? fechaCreacion,
  }) {
    return Venta(
      id: id ?? this.id,
      numeroVenta: numeroVenta ?? this.numeroVenta,
      fechaVenta: fechaVenta ?? this.fechaVenta,
      subtotal: subtotal ?? this.subtotal,
      descuento: descuento ?? this.descuento,
      impuestos: impuestos ?? this.impuestos,
      total: total ?? this.total,
      metodoPago: metodoPago ?? this.metodoPago,
      rutaComprobantePago: rutaComprobantePago ?? this.rutaComprobantePago,
      cliente: cliente ?? this.cliente,
      vendedor: vendedor ?? this.vendedor,
      reciboEnviado: reciboEnviado ?? this.reciboEnviado,
      estaActivo: estaActivo ?? this.estaActivo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  String toString() {
    return 'Venta{id: $id, numeroVenta: $numeroVenta, fechaVenta: $fechaVenta, total: $total, metodoPago: $metodoPago}';
  }

  @override
  bool operator ==(Object otro) {
    if (identical(this, otro)) return true;
    return otro is Venta && otro.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  bool get esVentaDeHoy {
    final hoy = DateTime.now();
    final inicioDelDia = DateTime(hoy.year, hoy.month, hoy.day);
    final finDelDia = DateTime(hoy.year, hoy.month, hoy.day, 23, 59, 59);
    return fechaVenta.isAfter(inicioDelDia) && fechaVenta.isBefore(finDelDia);
  }

  bool get tieneDescuento => descuento > 0;

  bool get tieneImpuestos => impuestos > 0;

  bool get requiereComprobante => metodoPago.requiereComprobante;

  String get totalFormateado => 'S/ ${total.toStringAsFixed(2)}';

  String get fechaFormateada {
    return '${fechaVenta.day.toString().padLeft(2, '0')}/${fechaVenta.month.toString().padLeft(2, '0')}/${fechaVenta.year}';
  }

  String get horaFormateada {
    return '${fechaVenta.hour.toString().padLeft(2, '0')}:${fechaVenta.minute.toString().padLeft(2, '0')}';
  }
}