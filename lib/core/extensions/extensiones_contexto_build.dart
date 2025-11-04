// lib/core/extensions/extensiones_contexto_build.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/proveedor_idioma.dart';
import '../providers/proveedor_moneda.dart';

extension ExtensionesContextoBuild on BuildContext {
  String tr(String clave) {
    return Provider.of<ProveedorIdioma>(this, listen: false).traducir(clave);
  }

  String trParametros(String clave, Map<String, dynamic> parametros) {
    return Provider.of<ProveedorIdioma>(this, listen: false)
        .traducirConParametros(clave, parametros);
  }

  ProveedorIdioma get proveedorIdioma {
    return Provider.of<ProveedorIdioma>(this, listen: false);
  }

  ProveedorIdioma get observarProveedorIdioma {
    return Provider.of<ProveedorIdioma>(this, listen: true);
  }

  bool esIdiomaActivo(String codigoIdioma) {
    return proveedorIdioma.esIdiomaActivo(codigoIdioma);
  }

  String get saludoActual {
    return proveedorIdioma.obtenerSaludoActual();
  }

  String formatearFecha(DateTime fecha) {
    return proveedorIdioma.formatearFecha(fecha);
  }

  String formatDate(DateTime fecha) {
    return proveedorIdioma.formatearFecha(fecha);
  }

  String formatearHora(DateTime hora) {
    return proveedorIdioma.formatearHora(hora);
  }

  String formatearFechaCompleta(DateTime fecha) {
    return proveedorIdioma.formatearFechaCompleta(fecha);
  }

  String obtenerTiempoRelativo(DateTime fecha) {
    return proveedorIdioma.obtenerTiempoRelativo(fecha);
  }

  String get nombreApp {
    return proveedorIdioma.nombreApp;
  }

  String get mensajeBienvenida {
    return proveedorIdioma.mensajeBienvenida;
  }

  Locale get localeActual {
    return proveedorIdioma.localeActual;
  }

  ProveedorMoneda get proveedorMoneda {
    return Provider.of<ProveedorMoneda>(this, listen: false);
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

  String formatearPrecioConSeparadores(double precio, {int decimales = 2}) {
    return proveedorMoneda.formatearPrecioConSeparadores(precio,
        decimales: decimales);
  }

  String get simboloMonedaActual {
    return proveedorMoneda.simboloMoneda;
  }

  String get nombreMonedaActual {
    return proveedorMoneda.nombreMoneda;
  }

  String get codigoMonedaActual {
    return proveedorMoneda.codigoMoneda;
  }

  double? analizarPrecio(String textoPrecio) {
    return proveedorMoneda.analizarPrecio(textoPrecio);
  }

  String formatearPorcentaje(double porcentaje, {int decimales = 1}) {
    return proveedorMoneda.formatearPorcentaje(porcentaje,
        decimales: decimales);
  }
}

extension ExtensionProveedorGenerico on BuildContext {
  T obtenerProveedor<T>({bool escuchar = false}) {
    try {
      return Provider.of<T>(this, listen: escuchar);
    } catch (e) {
      throw Exception('Proveedor $T no encontrado en el contexto');
    }
  }

  T? obtenerProveedorOpcional<T>({bool escuchar = false}) {
    try {
      return Provider.of<T>(this, listen: escuchar);
    } catch (e) {
      return null;
    }
  }
}

extension ExtensionTema on BuildContext {
  ThemeData get tema => Theme.of(this);
  TextTheme get estilosTexto => tema.textTheme;
  ColorScheme get esquemaColores => tema.colorScheme;

  Color get colorPrimario => esquemaColores.primary;
  Color get colorSecundario => esquemaColores.secondary;
  Color get colorFondo => esquemaColores.background;
  Color get colorSuperficie => esquemaColores.surface;
  Color get colorError => esquemaColores.error;

  TextStyle get textoTitulo => estilosTexto.titleLarge ?? const TextStyle();
  TextStyle get textoSubtitulo => estilosTexto.titleMedium ?? const TextStyle();
  TextStyle get textoCuerpo => estilosTexto.bodyLarge ?? const TextStyle();
  TextStyle get textoPequeno => estilosTexto.bodySmall ?? const TextStyle();
}

extension ExtensionMediaQuery on BuildContext {
  MediaQueryData get consultaMedia => MediaQuery.of(this);
  Size get tamanoDispositivo => consultaMedia.size;
  EdgeInsets get relleno => consultaMedia.padding;
  EdgeInsets get rellenoVista => consultaMedia.viewInsets;

  double get ancho => tamanoDispositivo.width;
  double get alto => tamanoDispositivo.height;
  double get densidadPixeles => consultaMedia.devicePixelRatio;

  bool get esTelefonoChico => ancho < 600;
  bool get esTablet => ancho >= 600 && ancho < 1200;
  bool get esEscritorioChico => ancho >= 1200;
  bool get esPaisaje => ancho > alto;
  bool get esRetrato => alto > ancho;
}

extension ExtensionNavegacion on BuildContext {
  NavigatorState get navegador => Navigator.of(this);

  void irAtras() {
    if (navegador.canPop()) {
      navegador.pop();
    }
  }

  void irAtrasCon<T>(T resultado) {
    navegador.pop(resultado);
  }

  Future<T?> irA<T>(Widget pagina) {
    return navegador.push<T>(
      MaterialPageRoute(builder: (_) => pagina),
    );
  }

  Future<T?> irANombrado<T>(String ruta, {Object? argumentos}) {
    return navegador.pushNamed<T>(ruta, arguments: argumentos);
  }

  Future<T?> reemplazarCon<T>(Widget pagina) {
    return navegador.pushReplacement<T, dynamic>(
      MaterialPageRoute(builder: (_) => pagina),
    );
  }

  void limpiarYIrA(Widget pagina) {
    navegador.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => pagina),
      (ruta) => false,
    );
  }
}

extension ExtensionFocus on BuildContext {
  FocusNode get foco => FocusScope.of(this);

  void quitarFoco() {
    foco.unfocus();
  }

  void enfocar(FocusNode nodoFoco) {
    FocusScope.of(this).requestFocus(nodoFoco);
  }
}

extension ExtensionSnackBar on BuildContext {
  void mostrarMensaje(
    String mensaje, {
    Color? colorFondo,
    Duration duracion = const Duration(seconds: 3),
    SnackBarAction? accion,
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: colorFondo,
        duration: duracion,
        action: accion,
      ),
    );
  }

  void mostrarExito(String mensaje) {
    mostrarMensaje(
      mensaje,
      colorFondo: Colors.green,
    );
  }

  void mostrarError(String mensaje) {
    mostrarMensaje(
      mensaje,
      colorFondo: Colors.red,
    );
  }

  void mostrarAdvertencia(String mensaje) {
    mostrarMensaje(
      mensaje,
      colorFondo: Colors.orange,
    );
  }

  void mostrarInfo(String mensaje) {
    mostrarMensaje(
      mensaje,
      colorFondo: Colors.blue,
    );
  }
}
