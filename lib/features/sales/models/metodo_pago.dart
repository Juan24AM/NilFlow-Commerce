// lib/features/sales/models/metodo_pago.dart
enum MetodoPago {
  efectivo('Efectivo', 'efectivo'),
  yape('Yape', 'yape'),
  plin('Plin', 'plin'),
  billeteraDigital('Billetera Digital', 'billetera_digital');

  const MetodoPago(this.nombreMostrar, this.valor);

  final String nombreMostrar;
  final String valor;

  static MetodoPago desdeTexto(String valor) {
    return MetodoPago.values.firstWhere(
      (metodo) => metodo.valor == valor,
      orElse: () => MetodoPago.efectivo,
    );
  }

  bool get requiereComprobante => this == yape || this == plin || this == billeteraDigital;

  String get icono {
    switch (this) {
      case MetodoPago.efectivo:
        return '💵';
      case MetodoPago.yape:
        return '📱';
      case MetodoPago.plin:
        return '📱';
      case MetodoPago.billeteraDigital:
        return '💳';
    }
  }
}