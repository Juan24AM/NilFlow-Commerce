// lib/features/products/models/extensiones_lote.dart
import 'lote.dart';

extension ExtensionesInventarioLote on Lote {
  bool get tieneStock => cantidadActual > 0;

  bool get estaVencido {
    if (fechaVencimiento == null) return false;
    return DateTime.now().isAfter(fechaVencimiento!);
  }

  bool get proximoAVencer {
    if (fechaVencimiento == null) return false;
    if (estaVencido) return false;

    final diasParaVencer = this.diasParaVencer;
    return diasParaVencer <= 7;
  }

  int get diasParaVencer {
    if (fechaVencimiento == null) return 999999;
    if (estaVencido) return 0;

    final diferencia = fechaVencimiento!.difference(DateTime.now());
    return diferencia.inDays;
  }

  DateTime get fechaIngreso {
    return DateTime.now();
  }

  String get numeroLoteParaMostrar =>
      numeroLote ?? codigoLoteInterno ?? 'SIN-NUMERO';

  String? get nombreProducto {
    try {
      return (this as dynamic).productoNombre;
    } catch (e) {
      return null;
    }
  }

  double get porcentajeStockRestante {
    if (cantidadInicial <= 0) return 0.0;
    return (cantidadActual / cantidadInicial) * 100;
  }

  String get textoEstadoVencimiento {
    if (fechaVencimiento == null) {
      return 'Sin fecha de vencimiento';
    }

    if (estaVencido) {
      return 'Vencido';
    }

    if (proximoAVencer) {
      final dias = diasParaVencer;
      if (dias == 0) return 'Vence hoy';
      if (dias == 1) return 'Vence mañana';
      return 'Vence en $dias días';
    }

    return 'Vigente';
  }

  bool get necesitaAtencion => (estaVencido || proximoAVencer) && tieneStock;

  int get prioridad {
    if (estaVencido && tieneStock) return 2;
    if (proximoAVencer && tieneStock) return 1;
    return 0;
  }
}
