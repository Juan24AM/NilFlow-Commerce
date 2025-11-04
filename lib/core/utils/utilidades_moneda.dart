// lib/core/utils/utilidades_moneda.dart
import '../providers/proveedor_moneda.dart';

class UtilidadesMoneda {
  static String formatearPrecio(
      double precio, ProveedorMoneda proveedorMoneda) {
    return proveedorMoneda.formatearPrecio(precio);
  }

  static String formatearPrecioCorto(
      double precio, ProveedorMoneda proveedorMoneda) {
    return proveedorMoneda.formatearPrecioCorto(precio);
  }

  static String formatearPrecioConSeparadores(
      double precio, ProveedorMoneda proveedorMoneda,
      {int decimales = 2}) {
    return proveedorMoneda.formatearPrecioConSeparadores(precio,
        decimales: decimales);
  }

  static String obtenerSimboloMoneda(ProveedorMoneda proveedorMoneda) {
    return proveedorMoneda.simboloMoneda;
  }

  static String obtenerNombreMoneda(ProveedorMoneda proveedorMoneda) {
    return proveedorMoneda.nombreMoneda;
  }

  static String obtenerCodigoMoneda(ProveedorMoneda proveedorMoneda) {
    return proveedorMoneda.codigoMoneda;
  }

  static bool esPrecioValido(
      String textoPrecio, ProveedorMoneda proveedorMoneda) {
    if (textoPrecio.isEmpty) return false;

    String textoLimpio = textoPrecio
        .replaceAll(proveedorMoneda.simboloMoneda, '')
        .replaceAll(' ', '')
        .replaceAll(',', '.');

    final precio = double.tryParse(textoLimpio);
    return precio != null && precio >= 0;
  }

  static double? analizarPrecio(
      String textoPrecio, ProveedorMoneda proveedorMoneda) {
    if (textoPrecio.isEmpty) return null;

    String textoLimpio = textoPrecio
        .replaceAll(proveedorMoneda.simboloMoneda, '')
        .replaceAll(' ', '')
        .replaceAll(',', '.');

    return double.tryParse(textoLimpio);
  }

  static String formatearPorcentaje(double porcentaje, {int decimales = 1}) {
    return '${porcentaje.toStringAsFixed(decimales)}%';
  }

  static bool esMonedaSoportada(
      String codigoMoneda, ProveedorMoneda proveedorMoneda) {
    return proveedorMoneda.esMonedaSoportada(codigoMoneda);
  }

  static String obtenerSimboloParaMoneda(
      String codigoMoneda, ProveedorMoneda proveedorMoneda) {
    return proveedorMoneda.obtenerSimboloParaMoneda(codigoMoneda);
  }

  static String obtenerNombreParaMoneda(
      String codigoMoneda, ProveedorMoneda proveedorMoneda) {
    return proveedorMoneda.obtenerNombreParaMoneda(codigoMoneda);
  }

  static Map<String, String> obtenerConfiguracionMoneda(
      ProveedorMoneda proveedorMoneda) {
    return proveedorMoneda.obtenerConfiguracionMoneda();
  }

  static String formatearConMonedaEspecifica(
      double precio, String codigoMoneda, ProveedorMoneda proveedorMoneda) {
    final simbolo = proveedorMoneda.obtenerSimboloParaMoneda(codigoMoneda);
    return '$simbolo${precio.toStringAsFixed(2)}';
  }

  static bool compararPrecios(double precio1, double precio2,
      {double tolerancia = 0.01}) {
    return (precio1 - precio2).abs() <= tolerancia;
  }

  static double calcularDescuento(
      double precioOriginal, double precioConDescuento) {
    if (precioOriginal <= 0) return 0.0;
    return ((precioOriginal - precioConDescuento) / precioOriginal) * 100;
  }

  static double aplicarDescuento(double precio, double porcentajeDescuento) {
    if (porcentajeDescuento < 0 || porcentajeDescuento > 100) return precio;
    return precio * (1 - (porcentajeDescuento / 100));
  }

  static double calcularImpuesto(double precio, double porcentajeImpuesto) {
    return precio * (porcentajeImpuesto / 100);
  }

  static double calcularPrecioConImpuesto(
      double precio, double porcentajeImpuesto) {
    return precio + calcularImpuesto(precio, porcentajeImpuesto);
  }

  static String formatearRango(double precioMinimo, double precioMaximo,
      ProveedorMoneda proveedorMoneda) {
    return '${formatearPrecio(precioMinimo, proveedorMoneda)} - ${formatearPrecio(precioMaximo, proveedorMoneda)}';
  }

  static bool esPrecioEnRango(double precio, double minimo, double maximo) {
    return precio >= minimo && precio <= maximo;
  }

  static double redondearPrecio(double precio, {int decimales = 2}) {
    final factor = 1.0 * (10 * decimales);
    return (precio * factor).round() / factor;
  }

  static List<double> obtenerRangoPrecios(List<double> precios) {
    if (precios.isEmpty) return [0.0, 0.0];

    precios.sort();
    return [precios.first, precios.last];
  }

  static double calcularPromedio(List<double> precios) {
    if (precios.isEmpty) return 0.0;

    final suma = precios.reduce((a, b) => a + b);
    return suma / precios.length;
  }

  static double obtenerMediana(List<double> precios) {
    if (precios.isEmpty) return 0.0;

    final listaCopia = List<double>.from(precios)..sort();
    final longitud = listaCopia.length;

    if (longitud % 2 == 0) {
      return (listaCopia[longitud ~/ 2 - 1] + listaCopia[longitud ~/ 2]) / 2;
    } else {
      return listaCopia[longitud ~/ 2];
    }
  }

  static String formatearDiferenciaPrecio(
      double precio1, double precio2, ProveedorMoneda proveedorMoneda) {
    final diferencia = precio2 - precio1;
    final simbolo = diferencia >= 0 ? '+' : '';
    return '$simbolo${formatearPrecio(diferencia.abs(), proveedorMoneda)}';
  }

  static bool esPrecioMayor(double precio1, double precio2,
      {double tolerancia = 0.01}) {
    return precio1 > precio2 + tolerancia;
  }

  static bool esPrecioMenor(double precio1, double precio2,
      {double tolerancia = 0.01}) {
    return precio1 < precio2 - tolerancia;
  }

  static String obtenerDescripcionPrecio(
      double precio, ProveedorMoneda proveedorMoneda) {
    if (precio == 0) return 'Gratis';
    if (precio < 0) return 'Crédito';
    return formatearPrecio(precio, proveedorMoneda);
  }

  static Map<String, dynamic> analizarListaPrecios(
      List<double> precios, ProveedorMoneda proveedorMoneda) {
    if (precios.isEmpty) {
      return {
        'total': 0,
        'promedio': 0.0,
        'minimo': 0.0,
        'maximo': 0.0,
        'mediana': 0.0,
        'suma': 0.0,
      };
    }

    final suma = precios.reduce((a, b) => a + b);
    final promedio = suma / precios.length;
    final rango = obtenerRangoPrecios(precios);
    final mediana = obtenerMediana(precios);

    return {
      'total': precios.length,
      'promedio': redondearPrecio(promedio),
      'minimo': rango[0],
      'maximo': rango[1],
      'mediana': redondearPrecio(mediana),
      'suma': redondearPrecio(suma),
    };
  }
}
