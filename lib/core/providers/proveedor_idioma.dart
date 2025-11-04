// lib/core/providers/proveedor_idioma.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/idiomas_app.dart';

class ProveedorIdioma extends ChangeNotifier {
  String _idiomaActual = IdiomasApp.idiomaPorDefecto;
  SharedPreferences? _prefs;
  bool _estaInicializado = false;

  static const String _claveIdioma = 'app_language';

  String get idiomaActual => _idiomaActual;
  bool get estaInicializado => _estaInicializado;

  String get nombreIdiomaActual {
    return IdiomasApp.obtenerInfoIdioma(_idiomaActual)?.nombre ?? 'Español';
  }

  String get banderaIdiomaActual {
    return IdiomasApp.obtenerInfoIdioma(_idiomaActual)?.bandera ?? '🇪🇸';
  }

  ProveedorIdioma() {
    _inicializar();
  }

  Future<void> _inicializar() async {
    await cargarIdiomaGuardado();
    IdiomasApp.precargarTodosLosIdiomas();
    _estaInicializado = true;
    notifyListeners();
  }

  Future<void> cargarIdiomaGuardado() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      final idiomaGuardado = _prefs!.getString(_claveIdioma);

      if (idiomaGuardado != null && IdiomasApp.esSoportado(idiomaGuardado)) {
        _idiomaActual = idiomaGuardado;
      }
    } catch (e) {
      debugPrint('Error cargando idioma guardado: $e');
    }
  }

  Future<bool> cambiarIdioma(String codigoIdioma) async {
    if (!IdiomasApp.esSoportado(codigoIdioma) ||
        _idiomaActual == codigoIdioma) {
      return false;
    }

    try {
      IdiomasApp.precargarIdioma(codigoIdioma);

      _idiomaActual = codigoIdioma;

      _prefs ??= await SharedPreferences.getInstance();
      await _prefs!.setString(_claveIdioma, codigoIdioma);

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error guardando idioma: $e');
      return false;
    }
  }

  String traducir(String clave) {
    return IdiomasApp.traducir(_idiomaActual, clave);
  }

  String traducirConParametros(String clave, Map<String, dynamic> parametros) {
    String traduccion = traducir(clave);

    parametros.forEach((claveParametro, valor) {
      traduccion = traduccion.replaceAll('{$claveParametro}', valor.toString());
    });

    return traduccion;
  }

  List<OpcionIdioma> get idiomasDisponibles {
    return IdiomasApp.idiomasSoportados.map((codigo) {
      final info = IdiomasApp.obtenerInfoIdioma(codigo);
      return OpcionIdioma(
        codigo: codigo,
        nombre: info?.nombre ?? codigo,
        bandera: info?.bandera ?? '🏳️',
        estaSeleccionado: _idiomaActual == codigo,
      );
    }).toList();
  }

  bool esIdiomaActivo(String codigoIdioma) {
    return _idiomaActual == codigoIdioma;
  }

  TextDirection get direccionTexto => TextDirection.ltr;

  String get nombreApp => traducir('nombre_app');
  String get mensajeBienvenida => traducir('bienvenido');

  String obtenerSaludoActual() {
    final hora = DateTime.now().hour;
    if (hora < 12) {
      return traducir('buenos_dias');
    } else if (hora < 18) {
      return traducir('buenas_tardes');
    } else {
      return traducir('buenas_noches');
    }
  }

  String formatearFecha(DateTime fecha) {
    switch (_idiomaActual) {
      case 'es':
        return '${fecha.day}/${fecha.month}/${fecha.year}';
      case 'en':
        return '${fecha.month}/${fecha.day}/${fecha.year}';
      case 'it':
        return '${fecha.day}/${fecha.month}/${fecha.year}';
      default:
        return '${fecha.day}/${fecha.month}/${fecha.year}';
    }
  }

  String formatearHora(DateTime hora) {
    final horaDelDia = hora.hour;
    final minuto = hora.minute;

    switch (_idiomaActual) {
      case 'en':
        final hora12 = horaDelDia == 0
            ? 12
            : (horaDelDia > 12 ? horaDelDia - 12 : horaDelDia);
        final periodo = horaDelDia < 12 ? 'AM' : 'PM';
        return '${hora12.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')} $periodo';
      default:
        return '${horaDelDia.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';
    }
  }

  String formatearFechaCompleta(DateTime fecha) {
    final diasSemana = {
      'es': [
        'Domingo',
        'Lunes',
        'Martes',
        'Miércoles',
        'Jueves',
        'Viernes',
        'Sábado'
      ],
      'en': [
        'Sunday',
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday'
      ],
      'it': [
        'Domenica',
        'Lunedì',
        'Martedì',
        'Mercoledì',
        'Giovedì',
        'Venerdì',
        'Sabato'
      ],
    };

    final meses = {
      'es': [
        'Enero',
        'Febrero',
        'Marzo',
        'Abril',
        'Mayo',
        'Junio',
        'Julio',
        'Agosto',
        'Septiembre',
        'Octubre',
        'Noviembre',
        'Diciembre'
      ],
      'en': [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ],
      'it': [
        'Gennaio',
        'Febbraio',
        'Marzo',
        'Aprile',
        'Maggio',
        'Giugno',
        'Luglio',
        'Agosto',
        'Settembre',
        'Ottobre',
        'Novembre',
        'Dicembre'
      ],
    };

    final diaSemana = diasSemana[_idiomaActual]?[fecha.weekday % 7] ??
        diasSemana['es']![fecha.weekday % 7];
    final nombreMes =
        meses[_idiomaActual]?[fecha.month - 1] ?? meses['es']![fecha.month - 1];

    switch (_idiomaActual) {
      case 'en':
        return '$diaSemana, $nombreMes ${fecha.day}, ${fecha.year}';
      case 'it':
        return '$diaSemana, ${fecha.day} $nombreMes ${fecha.year}';
      default:
        return '$diaSemana, ${fecha.day} de $nombreMes de ${fecha.year}';
    }
  }

  String obtenerTiempoRelativo(DateTime fecha) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha);

    if (diferencia.inDays > 0) {
      if (diferencia.inDays == 1) {
        return traducir('ayer');
      } else if (diferencia.inDays < 7) {
        return '${diferencia.inDays} ${traducir('dias')}';
      } else if (diferencia.inDays < 30) {
        final semanas = (diferencia.inDays / 7).floor();
        return '$semanas ${traducir(semanas == 1 ? 'semana' : 'semanas')}';
      } else if (diferencia.inDays < 365) {
        final meses = (diferencia.inDays / 30).floor();
        return '$meses ${traducir(meses == 1 ? 'mes' : 'meses')}';
      } else {
        final anos = (diferencia.inDays / 365).floor();
        return '$anos ${traducir(anos == 1 ? 'ano' : 'anos')}';
      }
    } else if (diferencia.inHours > 0) {
      return '${diferencia.inHours} ${traducir(diferencia.inHours == 1 ? 'hora' : 'horas')}';
    } else if (diferencia.inMinutes > 0) {
      return '${diferencia.inMinutes} ${traducir(diferencia.inMinutes == 1 ? 'minuto' : 'minutos')}';
    } else {
      return traducir('ahora');
    }
  }

  String obtenerSeparadorDecimal() {
    switch (_idiomaActual) {
      case 'es':
        return ',';
      case 'en':
        return '.';
      case 'it':
        return ',';
      default:
        return ',';
    }
  }

  String obtenerSeparadorMiles() {
    switch (_idiomaActual) {
      case 'es':
        return '.';
      case 'en':
        return ',';
      case 'it':
        return '.';
      default:
        return '.';
    }
  }

  String formatearNumero(double numero, {int decimales = 2}) {
    final separadorDecimal = obtenerSeparadorDecimal();
    final separadorMiles = obtenerSeparadorMiles();

    final numeroFormateado = numero.toStringAsFixed(decimales);
    final partes = numeroFormateado.split('.');

    String parteEntera = partes[0];
    final parteDecimal = partes.length > 1 ? partes[1] : '';

    if (parteEntera.length > 3) {
      final regex = RegExp(r'(\d)(?=(\d{3})+(?!\d))');
      parteEntera = parteEntera.replaceAllMapped(
          regex, (match) => '${match.group(1)}$separadorMiles');
    }

    if (decimales > 0 && parteDecimal.isNotEmpty) {
      return '$parteEntera$separadorDecimal$parteDecimal';
    } else {
      return parteEntera;
    }
  }

  bool esRtl() {
    return false;
  }

  Locale get localeActual {
    switch (_idiomaActual) {
      case 'es':
        return const Locale('es', 'ES');
      case 'en':
        return const Locale('en', 'US');
      case 'it':
        return const Locale('it', 'IT');
      default:
        return const Locale('es', 'ES');
    }
  }

  String obtenerCodigoIdiomaCompleto() {
    switch (_idiomaActual) {
      case 'es':
        return 'es_ES';
      case 'en':
        return 'en_US';
      case 'it':
        return 'it_IT';
      default:
        return 'es_ES';
    }
  }
}

class OpcionIdioma {
  final String codigo;
  final String nombre;
  final String bandera;
  final bool estaSeleccionado;

  const OpcionIdioma({
    required this.codigo,
    required this.nombre,
    required this.bandera,
    required this.estaSeleccionado,
  });

  OpcionIdioma copiarCon({bool? estaSeleccionado}) {
    return OpcionIdioma(
      codigo: codigo,
      nombre: nombre,
      bandera: bandera,
      estaSeleccionado: estaSeleccionado ?? this.estaSeleccionado,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OpcionIdioma &&
          runtimeType == other.runtimeType &&
          codigo == other.codigo;

  @override
  int get hashCode => codigo.hashCode;
}
