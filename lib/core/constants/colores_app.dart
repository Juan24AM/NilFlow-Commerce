// lib/core/constants/colores_app.dart
import 'package:flutter/material.dart';

class ColoresApp {
  ColoresApp._();

  static const Color principal = Color(0xFF1E3A8A);
  static const Color principalClaro = Color(0xFF3B82F6);
  static const Color principalOscuro = Color(0xFF1E2A78);

  static const Color acento = Color(0xFFFDBA74);
  static const Color acentoBrillante = Color(0xFFFBBF24);
  static const Color acentoClaro = Color(0xFFFEF3C7);
  static const Color acentoOscuro = Color(0xFFD97706);

  static const Color secundario = Color(0xFF6366F1);
  static const Color secundarioClaro = Color(0xFF818CF8);

  static const Color fondo = Color(0xFFFAFAFA);
  static const Color superficie = Color(0xFFFFFFFF);
  static const Color superficieClara = Color(0xFFF8FAFC);
  static const Color fondoTarjeta = Color(0xFFFFFFFF);

  static const Color textoPrincipal = Color(0xFF1F2937);
  static const Color textoSecundario = Color(0xFF6B7280);
  static const Color textoTerciario = Color(0xFF9CA3AF);
  static const Color textoEnPrincipal = Color(0xFFFFFFFF);
  static const Color textoEnAcento = Color(0xFF1F2937);

  static const Color exitoso = Color(0xFF10B981);
  static const Color exitosoClaro = Color(0xFF6EE7B7);
  static const Color exitosoOscuro = Color(0xFF047857);

  static const Color advertencia = Color(0xFFF59E0B);
  static const Color advertenciaClara = Color(0xFFFDE68A);
  static const Color advertenciaOscura = Color(0xFFD97706);

  static const Color error = Color(0xFFEF4444);
  static const Color errorClaro = Color(0xFFFECACA);
  static const Color errorOscuro = Color(0xFFDC2626);

  static const Color informacion = Color(0xFF3B82F6);
  static const Color informacionClara = Color(0xFFBFDBFE);
  static const Color informacionOscura = Color(0xFF1D4ED8);

  static const Color divisor = Color(0xFFE5E7EB);
  static const Color borde = Color(0xFFD1D5DB);
  static const Color sombra = Color(0x1A000000);
  static const Color superposicion = Color(0x80000000);

  static LinearGradient? _gradientePrincipal;
  static LinearGradient get gradientePrincipal {
    _gradientePrincipal ??= const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF3B82F6), Color(0xFF1E3A8A)],
    );
    return _gradientePrincipal!;
  }

  static LinearGradient? _gradienteAcento;
  static LinearGradient get gradienteAcento {
    _gradienteAcento ??= const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFBBF24), Color(0xFFFDBA74)],
    );
    return _gradienteAcento!;
  }

  static LinearGradient? _gradienteExitoso;
  static LinearGradient get gradienteExitoso {
    _gradienteExitoso ??= const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF10B981), Color(0xFF047857)],
    );
    return _gradienteExitoso!;
  }

  static const List<Color> coloresGraficos = [
    Color(0xFFFBBF24),
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF6366F1),
    Color(0xFFEF4444),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
  ];

  static const Color fondoOscuro = Color(0xFF0F172A);
  static const Color superficieOscura = Color(0xFF1E293B);
  static const Color textoPrincipalOscuro = Color(0xFFF1F5F9);

  static MaterialColor? _palettaPrincipal;
  static MaterialColor get palettaPrincipal {
    _palettaPrincipal ??= MaterialColor(
      principal.value,
      const {
        50: Color(0xFFE7F0FF),
        100: Color(0xFFC3D9FE),
        200: Color(0xFF93BBFD),
        300: Color(0xFF629DFC),
        400: Color(0xFF3B82F6),
        500: Color(0xFF1E3A8A),
        600: Color(0xFF1A2F6F),
        700: Color(0xFF162558),
        800: Color(0xFF111B42),
        900: Color(0xFF0D1430),
      },
    );
    return _palettaPrincipal!;
  }

  static MaterialColor? _paletaAcento;
  static MaterialColor get paletaAcento {
    _paletaAcento ??= MaterialColor(
      acento.value,
      const {
        50: Color(0xFFFFFBEB),
        100: Color(0xFFFEF3C7),
        200: Color(0xFFFDE68A),
        300: Color(0xFFFCD34D),
        400: Color(0xFFFBBF24),
        500: Color(0xFFFDBA74),
        600: Color(0xFFD97706),
        700: Color(0xFFB45309),
        800: Color(0xFF92400E),
        900: Color(0xFF78350F),
      },
    );
    return _paletaAcento!;
  }

  static Color conOpacidad(Color color, double opacidad) {
    return color.withOpacity(opacidad);
  }

  static bool esClaro(Color color) {
    return color.computeLuminance() > 0.5;
  }

  static Color obtenerColorTextoPara(Color colorFondo) {
    return esClaro(colorFondo) ? textoPrincipal : textoEnPrincipal;
  }

  static Color obtenerColorEstado({
    required bool estaOk,
    required bool esAdvertencia,
    required bool esError,
  }) {
    if (esError) return error;
    if (esAdvertencia) return advertencia;
    if (estaOk) return exitoso;
    return informacion;
  }

  static List<BoxShadow>? _sombraTarjeta;
  static List<BoxShadow> get sombraTarjeta {
    _sombraTarjeta ??= [
      const BoxShadow(
        color: sombra,
        offset: Offset(0, 2),
        blurRadius: 4,
        spreadRadius: 0,
      ),
    ];
    return _sombraTarjeta!;
  }

  static List<BoxShadow>? _sombraElevada;
  static List<BoxShadow> get sombraElevada {
    _sombraElevada ??= [
      const BoxShadow(
        color: sombra,
        offset: Offset(0, 4),
        blurRadius: 12,
        spreadRadius: 0,
      ),
      BoxShadow(
        color: sombra.withOpacity(0.08),
        offset: const Offset(0, 2),
        blurRadius: 4,
        spreadRadius: 0,
      ),
    ];
    return _sombraElevada!;
  }

  static ThemeData? _temaClaro;
  static ThemeData get temaClaro {
    _temaClaro ??= ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSwatch(
        primarySwatch: palettaPrincipal,
        accentColor: acento,
        backgroundColor: fondo,
        errorColor: error,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: fondo,
      cardColor: fondoTarjeta,
      dividerColor: divisor,
      appBarTheme: const AppBarTheme(
        backgroundColor: principal,
        foregroundColor: textoEnPrincipal,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: principal,
          foregroundColor: textoEnPrincipal,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: superficie,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: principal, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
    return _temaClaro!;
  }
}
