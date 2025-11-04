// lib/core/providers/proveedor_moneda.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProveedorMoneda with ChangeNotifier {
  static const String _claveMoneda = 'selected_currency';

  String _monedaActual = 'USD';
  SharedPreferences? _prefs;

  static const Map<String, Map<String, String>> _monedasDisponibles = {
    'USD': {
      'nombre': 'Dólar',
      'simbolo': '\$',
      'codigo': 'USD',
      'locale': 'en_US',
    },
    'EUR': {
      'nombre': 'Euro',
      'simbolo': '€',
      'codigo': 'EUR',
      'locale': 'es_ES',
    },
    'PEN': {
      'nombre': 'Sol',
      'simbolo': 'S/.',
      'codigo': 'PEN',
      'locale': 'es_PE',
    },
  };

  String get monedaActual => _monedaActual;
  String get simboloMoneda =>
      _monedasDisponibles[_monedaActual]?['simbolo'] ?? '\$';
  String get nombreMoneda =>
      _monedasDisponibles[_monedaActual]?['nombre'] ?? 'Dólar';
  String get codigoMoneda =>
      _monedasDisponibles[_monedaActual]?['codigo'] ?? 'USD';
  String get localeMoneda =>
      _monedasDisponibles[_monedaActual]?['locale'] ?? 'en_US';

  List<String> get monedasDisponibles => _monedasDisponibles.keys.toList();

  Map<String, String> obtenerInfoMoneda(String codigoMoneda) {
    return _monedasDisponibles[codigoMoneda] ?? _monedasDisponibles['USD']!;
  }

  ProveedorMoneda() {
    _cargarMoneda();
  }

  Future<void> _cargarMoneda() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final monedaGuardada = _prefs?.getString(_claveMoneda);

      if (monedaGuardada != null &&
          _monedasDisponibles.containsKey(monedaGuardada)) {
        _monedaActual = monedaGuardada;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error cargando moneda: $e');
    }
  }

  Future<void> establecerMoneda(String codigoMoneda) async {
    if (!_monedasDisponibles.containsKey(codigoMoneda)) {
      debugPrint('Moneda no soportada: $codigoMoneda');
      return;
    }

    if (_monedaActual != codigoMoneda) {
      _monedaActual = codigoMoneda;

      try {
        await _prefs?.setString(_claveMoneda, codigoMoneda);
      } catch (e) {
        debugPrint('Error guardando moneda: $e');
      }

      notifyListeners();
    }
  }

  String formatearPrecio(double precio) {
    switch (_monedaActual) {
      case 'USD':
        return '\$${precio.toStringAsFixed(2)}';
      case 'EUR':
        return '€${precio.toStringAsFixed(2)}';
      case 'PEN':
        return 'S/.${precio.toStringAsFixed(2)}';
      default:
        return '\$${precio.toStringAsFixed(2)}';
    }
  }

  String formatearPrecioCorto(double precio) {
    switch (_monedaActual) {
      case 'USD':
        return '\$${precio.toStringAsFixed(0)}';
      case 'EUR':
        return '€${precio.toStringAsFixed(0)}';
      case 'PEN':
        return 'S/.${precio.toStringAsFixed(0)}';
      default:
        return '\$${precio.toStringAsFixed(0)}';
    }
  }

  String formatearPrecioConSeparadores(double precio, {int decimales = 2}) {
    final numeroFormateado = precio.toStringAsFixed(decimales);
    final partes = numeroFormateado.split('.');

    String parteEntera = partes[0];
    final parteDecimal = partes.length > 1 ? partes[1] : '';

    if (parteEntera.length > 3) {
      final regex = RegExp(r'(\d)(?=(\d{3})+(?!\d))');
      parteEntera =
          parteEntera.replaceAllMapped(regex, (match) => '${match.group(1)},');
    }

    final precioConSeparadores = decimales > 0 && parteDecimal.isNotEmpty
        ? '$parteEntera.$parteDecimal'
        : parteEntera;

    switch (_monedaActual) {
      case 'USD':
        return '\$$precioConSeparadores';
      case 'EUR':
        return '€$precioConSeparadores';
      case 'PEN':
        return 'S/.$precioConSeparadores';
      default:
        return '\$$precioConSeparadores';
    }
  }

  String formatearPorcentaje(double porcentaje, {int decimales = 1}) {
    return '${porcentaje.toStringAsFixed(decimales)}%';
  }

  double? analizarPrecio(String textoPrecio) {
    if (textoPrecio.isEmpty) return null;

    String textoLimpio = textoPrecio
        .replaceAll(simboloMoneda, '')
        .replaceAll(' ', '')
        .replaceAll(',', '');

    return double.tryParse(textoLimpio);
  }

  bool esMonedaSoportada(String codigoMoneda) {
    return _monedasDisponibles.containsKey(codigoMoneda);
  }

  List<OpcionMoneda> get opcionesMoneda {
    return _monedasDisponibles.entries.map((entrada) {
      final info = entrada.value;
      return OpcionMoneda(
        codigo: entrada.key,
        nombre: info['nombre']!,
        simbolo: info['simbolo']!,
        estaSeleccionada: _monedaActual == entrada.key,
      );
    }).toList();
  }

  String obtenerSimboloParaMoneda(String codigoMoneda) {
    return _monedasDisponibles[codigoMoneda]?['simbolo'] ?? '\$';
  }

  String obtenerNombreParaMoneda(String codigoMoneda) {
    return _monedasDisponibles[codigoMoneda]?['nombre'] ?? 'Dólar';
  }

  bool esMonedaActual(String codigoMoneda) {
    return _monedaActual == codigoMoneda;
  }

  void reiniciarAMonedaPorDefecto() async {
    await establecerMoneda('USD');
  }

  Map<String, String> obtenerConfiguracionMoneda() {
    return {
      'monedaActual': _monedaActual,
      'nombreMoneda': nombreMoneda,
      'simboloMoneda': simboloMoneda,
      'codigoMoneda': codigoMoneda,
      'localeMoneda': localeMoneda,
    };
  }
}

class OpcionMoneda {
  final String codigo;
  final String nombre;
  final String simbolo;
  final bool estaSeleccionada;

  const OpcionMoneda({
    required this.codigo,
    required this.nombre,
    required this.simbolo,
    required this.estaSeleccionada,
  });

  OpcionMoneda copiarCon({bool? estaSeleccionada}) {
    return OpcionMoneda(
      codigo: codigo,
      nombre: nombre,
      simbolo: simbolo,
      estaSeleccionada: estaSeleccionada ?? this.estaSeleccionada,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OpcionMoneda &&
          runtimeType == other.runtimeType &&
          codigo == other.codigo;

  @override
  int get hashCode => codigo.hashCode;

  @override
  String toString() {
    return 'OpcionMoneda{codigo: $codigo, nombre: $nombre, simbolo: $simbolo}';
  }
}

extension ExtensionContextoMoneda on BuildContext {
  ProveedorMoneda get proveedorMoneda {
    try {
      return Provider.of<ProveedorMoneda>(this, listen: false);
    } catch (e) {
      return ProveedorMoneda();
    }
  }

  ProveedorMoneda get observarProveedorMoneda {
    return Provider.of<ProveedorMoneda>(this, listen: true);
  }

  String formatearPrecio(double precio) {
    return proveedorMoneda.formatearPrecio(precio);
  }

  String formatearPrecioCorto(double precio) {
    return proveedorMoneda.formatearPrecioCorto(precio);
  }

  String get simboloMonedaActual {
    return proveedorMoneda.simboloMoneda;
  }

  String get nombreMonedaActual {
    return proveedorMoneda.nombreMoneda;
  }
}
