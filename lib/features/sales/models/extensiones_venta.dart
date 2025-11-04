// lib/features/sales/models/extensiones_venta.dart
import 'venta.dart';
import 'metodo_pago.dart';

extension ExtensionesVenta on Venta {
  
  static String generarNumeroVenta() {
    final ahora = DateTime.now();
    final timestamp = ahora.millisecondsSinceEpoch.toString().substring(8);
    final prefijoFecha = '${ahora.year.toString().substring(2)}${ahora.month.toString().padLeft(2, '0')}${ahora.day.toString().padLeft(2, '0')}';
    return 'V$prefijoFecha$timestamp';
  }

  String get numeroVentaFormateado {
    if (numeroVenta.length >= 8) {
      final fecha = numeroVenta.substring(1, 7);
      final numero = numeroVenta.substring(7);
      return 'V-${fecha.substring(0, 2)}/${fecha.substring(2, 4)}/${fecha.substring(4, 6)}-$numero';
    }
    return numeroVenta;
  }

  String get fechaFormateada {
    return '${fechaVenta.day.toString().padLeft(2, '0')}/${fechaVenta.month.toString().padLeft(2, '0')}/${fechaVenta.year}';
  }

  String get horaFormateada {
    return '${fechaVenta.hour.toString().padLeft(2, '0')}:${fechaVenta.minute.toString().padLeft(2, '0')}';
  }

  String get totalFormateado {
    return 'S/ ${total.toStringAsFixed(2)}';
  }

  String get subtotalFormateado {
    return 'S/ ${subtotal.toStringAsFixed(2)}';
  }

  bool get tieneDescuento => descuento > 0;

  bool get tieneImpuestos => impuestos > 0;

  bool get requiereComprobantePago => metodoPago.requiereComprobante;

  bool get tieneComprobantePago => rutaComprobantePago != null && rutaComprobantePago!.isNotEmpty;

  String get estadoParaMostrar {
    if (!estaActivo) return 'Anulada';
    if (requiereComprobantePago && !tieneComprobantePago) return 'Pendiente comprobante';
    return 'Completada';
  }

  String get colorEstado {
    if (!estaActivo) return 'error';
    if (requiereComprobantePago && !tieneComprobantePago) return 'warning';
    return 'success';
  }

  bool get esHoy {
    final ahora = DateTime.now();
    return fechaVenta.year == ahora.year &&
           fechaVenta.month == ahora.month &&
           fechaVenta.day == ahora.day;
  }

  bool get esEstaSemana {
    final ahora = DateTime.now();
    final inicioSemana = ahora.subtract(Duration(days: ahora.weekday - 1));
    return fechaVenta.isAfter(inicioSemana.subtract(const Duration(days: 1)));
  }

  bool get esEsteMes {
    final ahora = DateTime.now();
    return fechaVenta.year == ahora.year && fechaVenta.month == ahora.month;
  }
}