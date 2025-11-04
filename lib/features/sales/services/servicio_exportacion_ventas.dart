// lib/features/sales/services/servicio_exportacion_ventas.dart
import 'dart:io';
import 'dart:convert';
import '../models/venta.dart';
import '../models/extensiones_venta.dart';
import '../../../core/database/ayudante_base_datos.dart';

class ServicioExportacionVentas {
  final AyudanteBaseDatos _ayudanteDB = AyudanteBaseDatos();

  Future<ResultadoExportacion> exportarVentasMensualesACSV({
    DateTime? mes,
    String? rutaPersonalizada,
  }) async {
    try {
      final mesObjetivo = mes ?? DateTime.now();
      final inicioDeMes = DateTime(mesObjetivo.year, mesObjetivo.month, 1);
      final finDeMes =
          DateTime(mesObjetivo.year, mesObjetivo.month + 1, 0, 23, 59, 59);

      final ventas = await _ayudanteDB.obtenerVentas(
        fechaInicio: inicioDeMes,
        fechaFin: finDeMes,
        activo: true,
      );

      if (ventas.isEmpty) {
        return ResultadoExportacion.error(
            'No hay ventas en el período seleccionado');
      }

      final contenidoCSV = await _generarCSVVentas(ventas);

      final nombreArchivo =
          'ventas_${mesObjetivo.year}_${mesObjetivo.month.toString().padLeft(2, '0')}.csv';
      final archivo =
          await _crearArchivo(nombreArchivo, contenidoCSV, rutaPersonalizada);

      return ResultadoExportacion.exitoso(
        archivo: archivo,
        conteoRegistros: ventas.length,
        mensaje:
            'Exportadas ${ventas.length} ventas del mes ${_obtenerNombreMes(mesObjetivo.month)} ${mesObjetivo.year}',
      );
    } catch (e) {
      return ResultadoExportacion.error('Error exportando ventas: $e');
    }
  }

  Future<ResultadoExportacion> exportarVentasPorRangoFechas({
    required DateTime fechaInicio,
    required DateTime fechaFin,
    String? rutaPersonalizada,
    FormatoExportacion formato = FormatoExportacion.csv,
  }) async {
    try {
      if (fechaInicio.isAfter(fechaFin)) {
        return ResultadoExportacion.error(
            'La fecha de inicio debe ser anterior a la fecha final');
      }

      final ventas = await _ayudanteDB.obtenerVentas(
        fechaInicio: fechaInicio,
        fechaFin: fechaFin,
        activo: true,
      );

      if (ventas.isEmpty) {
        return ResultadoExportacion.error(
            'No hay ventas en el período seleccionado');
      }

      String contenido;
      String nombreArchivo;

      switch (formato) {
        case FormatoExportacion.csv:
          contenido = await _generarCSVVentas(ventas);
          nombreArchivo =
              'ventas_${_formatearFechaParaNombreArchivo(fechaInicio)}_${_formatearFechaParaNombreArchivo(fechaFin)}.csv';
          break;
        case FormatoExportacion.json:
          contenido = await _generarJSONVentas(ventas);
          nombreArchivo =
              'ventas_${_formatearFechaParaNombreArchivo(fechaInicio)}_${_formatearFechaParaNombreArchivo(fechaFin)}.json';
          break;
        case FormatoExportacion.txt:
          contenido = await _generarTXTVentas(ventas);
          nombreArchivo =
              'ventas_${_formatearFechaParaNombreArchivo(fechaInicio)}_${_formatearFechaParaNombreArchivo(fechaFin)}.txt';
          break;
      }

      final archivo =
          await _crearArchivo(nombreArchivo, contenido, rutaPersonalizada);

      return ResultadoExportacion.exitoso(
        archivo: archivo,
        conteoRegistros: ventas.length,
        mensaje:
            'Exportadas ${ventas.length} ventas del ${_formatearFecha(fechaInicio)} al ${_formatearFecha(fechaFin)}',
      );
    } catch (e) {
      return ResultadoExportacion.error('Error exportando ventas: $e');
    }
  }

  Future<ResultadoEmail> enviarReporteVentasPorEmail({
    required String emailDestinatario,
    DateTime? mes,
    String? asuntoPersonalizado,
    String? mensajePersonalizado,
  }) async {
    try {
      final resultadoExportacion = await exportarVentasMensualesACSV(mes: mes);

      if (!resultadoExportacion.estaExitoso) {
        return ResultadoEmail.error(
            'Error preparando reporte: ${resultadoExportacion.error}');
      }

      final mesObjetivo = mes ?? DateTime.now();
      final asunto = asuntoPersonalizado ??
          'Reporte de Ventas - ${_obtenerNombreMes(mesObjetivo.month)} ${mesObjetivo.year}';

      final mensaje = mensajePersonalizado ??
          _generarMensajeEmailPorDefecto(
            conteoRegistros: resultadoExportacion.conteoRegistros!,
            mes: mesObjetivo,
          );

      final emailEnviado = await _enviarEmail(
        para: emailDestinatario,
        asunto: asunto,
        cuerpo: mensaje,
        rutaArchivo: resultadoExportacion.archivo!.path,
      );

      if (emailEnviado) {
        return ResultadoEmail.exitoso(
          'Reporte enviado exitosamente a $emailDestinatario',
        );
      } else {
        return ResultadoEmail.error('Error enviando email');
      }
    } catch (e) {
      return ResultadoEmail.error('Error enviando reporte: $e');
    }
  }

  Future<String> _generarCSVVentas(List<Map<String, dynamic>> ventas) async {
    final buffer = StringBuffer();

    buffer.writeln(
        'Numero_Venta,Fecha,Hora,Subtotal,Descuento,Impuestos,Total,Metodo_Pago,Cliente,Vendedor,Items,Productos');

    for (final venta in ventas) {
      final fechaVenta = DateTime.parse(venta['fecha_venta']);
      final fecha = _formatearFecha(fechaVenta);
      final hora =
          '${fechaVenta.hour.toString().padLeft(2, '0')}:${fechaVenta.minute.toString().padLeft(2, '0')}';

      final fila = [
        _escaparCSV(venta['numero_venta']?.toString() ?? ''),
        fecha,
        hora,
        (venta['subtotal'] ?? 0.0).toString(),
        (venta['descuento'] ?? 0.0).toString(),
        (venta['impuestos'] ?? 0.0).toString(),
        (venta['total'] ?? 0.0).toString(),
        _escaparCSV(venta['metodo_pago']?.toString() ?? ''),
        _escaparCSV(venta['cliente']?.toString() ?? ''),
        _escaparCSV(venta['vendedor']?.toString() ?? ''),
        (venta['total_items'] ?? 0).toString(),
        _escaparCSV(venta['productos_nombres']?.toString() ?? ''),
      ];

      buffer.writeln(fila.join(','));
    }

    return buffer.toString();
  }

  Future<String> _generarJSONVentas(List<Map<String, dynamic>> ventas) async {
    final datosVentas = {
      'fechaExportacion': DateTime.now().toIso8601String(),
      'totalRegistros': ventas.length,
      'ventas': ventas
          .map((venta) => {
                'numeroVenta': venta['numero_venta'],
                'fecha': venta['fecha_venta'],
                'subtotal': venta['subtotal'],
                'descuento': venta['descuento'],
                'impuestos': venta['impuestos'],
                'total': venta['total'],
                'metodoPago': venta['metodo_pago'],
                'cliente': venta['cliente'],
                'vendedor': venta['vendedor'],
                'conteoElementos': venta['total_items'],
                'productos': venta['productos_nombres'],
              })
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(datosVentas);
  }

  Future<String> _generarTXTVentas(List<Map<String, dynamic>> ventas) async {
    final buffer = StringBuffer();

    buffer.writeln('REPORTE DE VENTAS');
    buffer.writeln('=' * 50);
    buffer.writeln('Generado: ${_formatearFechaHora(DateTime.now())}');
    buffer.writeln('Total de ventas: ${ventas.length}');
    buffer.writeln();

    double totalGeneral = 0.0;

    for (int i = 0; i < ventas.length; i++) {
      final venta = ventas[i];
      final fechaVenta = DateTime.parse(venta['fecha_venta']);
      final total = (venta['total'] as num?)?.toDouble() ?? 0.0;
      totalGeneral += total;

      buffer.writeln('${i + 1}. ${venta['numero_venta']}');
      buffer.writeln('   Fecha: ${_formatearFechaHora(fechaVenta)}');
      buffer.writeln('   Total: S/ ${total.toStringAsFixed(2)}');
      buffer.writeln('   Método: ${venta['metodo_pago']}');
      if (venta['cliente'] != null && venta['cliente'].toString().isNotEmpty) {
        buffer.writeln('   Cliente: ${venta['cliente']}');
      }
      buffer.writeln('   Items: ${venta['total_items']}');
      buffer.writeln();
    }

    buffer.writeln('=' * 50);
    buffer.writeln('TOTAL GENERAL: S/ ${totalGeneral.toStringAsFixed(2)}');

    return buffer.toString();
  }

  Future<File> _crearArchivo(
      String nombreArchivo, String contenido, String? rutaPersonalizada) async {
    Directory directorio;

    if (rutaPersonalizada != null) {
      directorio = Directory(rutaPersonalizada);
    } else {
      directorio = Directory.systemTemp;
    }

    if (!await directorio.exists()) {
      await directorio.create(recursive: true);
    }

    final archivo = File('${directorio.path}/$nombreArchivo');
    await archivo.writeAsString(contenido, encoding: utf8);

    return archivo;
  }

  Future<bool> _enviarEmail({
    required String para,
    required String asunto,
    required String cuerpo,
    String? rutaArchivo,
  }) async {
    try {
      print('📧 Email simulado enviado a: $para');
      print('📧 Asunto: $asunto');
      print('📧 Adjunto: $rutaArchivo');

      await Future.delayed(const Duration(seconds: 2));

      return true;
    } catch (e) {
      print('Error enviando email: $e');
      return false;
    }
  }

  String _escaparCSV(String valor) {
    if (valor.contains(',') || valor.contains('"') || valor.contains('\n')) {
      return '"${valor.replaceAll('"', '""')}"';
    }
    return valor;
  }

  String _formatearFechaParaNombreArchivo(DateTime fecha) {
    return '${fecha.year}${fecha.month.toString().padLeft(2, '0')}${fecha.day.toString().padLeft(2, '0')}';
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }

  String _formatearFechaHora(DateTime fechaHora) {
    return '${_formatearFecha(fechaHora)} ${fechaHora.hour.toString().padLeft(2, '0')}:${fechaHora.minute.toString().padLeft(2, '0')}';
  }

  String _obtenerNombreMes(int mes) {
    const meses = [
      '',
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
    ];
    return meses[mes];
  }

  String _generarMensajeEmailPorDefecto({
    required int conteoRegistros,
    required DateTime mes,
  }) {
    return '''
Estimado/a,

Adjunto encontrará el reporte de ventas correspondiente al mes de ${_obtenerNombreMes(mes.month)} ${mes.year}.

Resumen:
- Total de ventas registradas: $conteoRegistros
- Período: ${_obtenerNombreMes(mes.month)} ${mes.year}
- Formato: CSV (Excel compatible)

Este reporte incluye todas las ventas activas del período con detalles de productos, métodos de pago y totales.

Saludos cordiales,
Sistema de Gestión de Tienda
    ''';
  }

  Future<EstadisticasExportacion> obtenerEstadisticasExportacion() async {
    try {
      final ahora = DateTime.now();
      final esteMes = DateTime(ahora.year, ahora.month, 1);
      final mesAnterior = DateTime(ahora.year, ahora.month - 1, 1);

      final ventasEsteMes = await _ayudanteDB.obtenerVentas(
        fechaInicio: esteMes,
        fechaFin: ahora,
        activo: true,
      );

      final ventasMesAnterior = await _ayudanteDB.obtenerVentas(
        fechaInicio: mesAnterior,
        fechaFin: esteMes.subtract(const Duration(days: 1)),
        activo: true,
      );

      return EstadisticasExportacion(
        ventasMesActual: ventasEsteMes.length,
        ventasMesAnterior: ventasMesAnterior.length,
        totalMesActual: ventasEsteMes.fold(
            0.0,
            (suma, venta) =>
                suma + ((venta['total'] as num?)?.toDouble() ?? 0.0)),
        totalMesAnterior: ventasMesAnterior.fold(
            0.0,
            (suma, venta) =>
                suma + ((venta['total'] as num?)?.toDouble() ?? 0.0)),
      );
    } catch (e) {
      return EstadisticasExportacion(
        ventasMesActual: 0,
        ventasMesAnterior: 0,
        totalMesActual: 0.0,
        totalMesAnterior: 0.0,
      );
    }
  }
}

enum FormatoExportacion { csv, json, txt }

class ResultadoExportacion {
  final bool estaExitoso;
  final File? archivo;
  final int? conteoRegistros;
  final String? mensaje;
  final String? error;

  const ResultadoExportacion._({
    required this.estaExitoso,
    this.archivo,
    this.conteoRegistros,
    this.mensaje,
    this.error,
  });

  factory ResultadoExportacion.exitoso({
    required File archivo,
    required int conteoRegistros,
    required String mensaje,
  }) {
    return ResultadoExportacion._(
      estaExitoso: true,
      archivo: archivo,
      conteoRegistros: conteoRegistros,
      mensaje: mensaje,
    );
  }

  factory ResultadoExportacion.error(String error) {
    return ResultadoExportacion._(
      estaExitoso: false,
      error: error,
    );
  }
}

class ResultadoEmail {
  final bool estaExitoso;
  final String? mensaje;
  final String? error;

  const ResultadoEmail._({
    required this.estaExitoso,
    this.mensaje,
    this.error,
  });

  factory ResultadoEmail.exitoso(String mensaje) {
    return ResultadoEmail._(
      estaExitoso: true,
      mensaje: mensaje,
    );
  }

  factory ResultadoEmail.error(String error) {
    return ResultadoEmail._(
      estaExitoso: false,
      error: error,
    );
  }
}

class EstadisticasExportacion {
  final int ventasMesActual;
  final int ventasMesAnterior;
  final double totalMesActual;
  final double totalMesAnterior;

  const EstadisticasExportacion({
    required this.ventasMesActual,
    required this.ventasMesAnterior,
    required this.totalMesActual,
    required this.totalMesAnterior,
  });

  double get porcentajeCrecimientoVentas {
    if (ventasMesAnterior == 0) return 0.0;
    return ((ventasMesActual - ventasMesAnterior) / ventasMesAnterior) * 100;
  }

  double get porcentajeCrecimientoIngresos {
    if (totalMesAnterior == 0) return 0.0;
    return ((totalMesActual - totalMesAnterior) / totalMesAnterior) * 100;
  }

  bool get tieneCrecimiento => porcentajeCrecimientoVentas > 0;
}

class ServicioValidacionExportacion {
  static ResultadoValidacion validarRangoFechas(DateTime inicio, DateTime fin) {
    final ahora = DateTime.now();

    if (inicio.isAfter(fin)) {
      return ResultadoValidacion.invalido(
          'La fecha de inicio debe ser anterior a la fecha final');
    }

    if (inicio.isAfter(ahora)) {
      return ResultadoValidacion.invalido(
          'La fecha de inicio no puede ser futura');
    }

    final diferenciaDias = fin.difference(inicio).inDays;
    if (diferenciaDias > 365) {
      return ResultadoValidacion.invalido(
          'El rango máximo de exportación es de 365 días');
    }

    return ResultadoValidacion.valido();
  }

  static ResultadoValidacion validarEmail(String email) {
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

    if (email.trim().isEmpty) {
      return ResultadoValidacion.invalido('El email es requerido');
    }

    if (!emailRegex.hasMatch(email)) {
      return ResultadoValidacion.invalido('Formato de email inválido');
    }

    return ResultadoValidacion.valido();
  }

  static ResultadoValidacion validarTamanoExportacion(int conteoRegistros) {
    const maxRegistros = 10000;

    if (conteoRegistros == 0) {
      return ResultadoValidacion.invalido('No hay registros para exportar');
    }

    if (conteoRegistros > maxRegistros) {
      return ResultadoValidacion.invalido(
          'Demasiados registros para exportar. Máximo: $maxRegistros');
    }

    return ResultadoValidacion.valido();
  }
}

class ResultadoValidacion {
  final bool esValido;
  final String? error;

  const ResultadoValidacion._({
    required this.esValido,
    this.error,
  });

  factory ResultadoValidacion.valido() {
    return const ResultadoValidacion._(esValido: true);
  }

  factory ResultadoValidacion.invalido(String error) {
    return ResultadoValidacion._(esValido: false, error: error);
  }
}
