// lib/core/constants/tamanos_app.dart
import 'package:flutter/material.dart';

class TamanosApp {
  TamanosApp._();

  static const double textoExtraSmall = 11.0;
  static const double textoSmall = 13.0;
  static const double textoMedium = 15.0;
  static const double textoLarge = 17.0;
  static const double textoExtraLarge = 20.0;
  static const double textoExtraExtraLarge = 24.0;
  static const double textoDisplay = 32.0;
  static const double textoHero = 40.0;

  static const double paddingExtraSmall = 6.0;
  static const double paddingSmall = 12.0;
  static const double paddingMedium = 20.0;
  static const double paddingLarge = 28.0;
  static const double paddingExtraLarge = 36.0;
  static const double paddingExtraExtraLarge = 48.0;

  static const double espaciadoSeccion = 40.0;
  static const double espaciadoComponente = 24.0;

  static const double iconoExtraSmall = 16.0;
  static const double iconoSmall = 20.0;
  static const double iconoMedium = 24.0;
  static const double iconoLarge = 32.0;
  static const double iconoExtraLarge = 40.0;
  static const double iconoExtraExtraLarge = 56.0;
  static const double iconoHero = 80.0;

  static const double alturaBoton = 52.0;
  static const double alturaBotonGrande = 64.0;
  static const double alturaBotonPequeno = 40.0;
  static const double anchoMinimoBoton = 140.0;
  static const double radioBoton = 16.0;
  static const double radioBotonGrande = 20.0;
  static const double radioBotonPequeno = 12.0;

  static const double alturaInput = 56.0;
  static const double radioInput = 16.0;
  static const double anchoBordeInput = 1.5;
  static const double anchoBordeInputEnfocado = 2.5;

  static const double radioTarjeta = 20.0;
  static const double radioTarjetaGrande = 24.0;
  static const double radioTarjetaPequena = 16.0;
  static const double elevacionTarjeta = 4.0;
  static const double elevacionTarjetaHover = 8.0;
  static const double radioContenedor = 16.0;
  static const double alturaTarjetaEstadistica = 140.0;

  static const double alturaAppBar = 64.0;
  static const double alturaNavegacionInferior = 70.0;
  static const double alturaBarraPestanas = 48.0;

  static const double puntoCorteMovil = 600.0;
  static const double puntoCorteTablet = 1024.0;
  static const double puntoCorteEscritorio = 1440.0;

  static const double radioAvatar = 28.0;
  static const double radioAvatarGrande = 40.0;
  static const double radioAvatarPequeno = 20.0;

  static const double alturaElementoLista = 64.0;
  static const double alturaMinimaElementoLista = 48.0;

  static const double tamanoFab = 64.0;
  static const double radioFab = 20.0;

  static const double paddingPantalla = 20.0;
  static const double paddingPantallaGrande = 32.0;
  static const double paddingDialogo = 28.0;
  static const double paddingModal = 24.0;
  static const double paddingSnackBar = 20.0;

  static const double alturaMaximaModalInferior = 500.0;
  static const double anchoCajon = 300.0;
  static const double tamanoIndicadorCarga = 28.0;
  static const double alturaIndicadorProgreso = 6.0;
  static const double grosorDivisor = 1.0;
  static const double anchoBorde = 1.5;

  static const int duracionAnimacionRapida = 200;
  static const int duracionAnimacionMedia = 300;
  static const int duracionAnimacionLenta = 500;

  static Duration? _animacionRapida;
  static Duration get animacionRapida {
    _animacionRapida ??= const Duration(milliseconds: duracionAnimacionRapida);
    return _animacionRapida!;
  }

  static Duration? _animacionMedia;
  static Duration get animacionMedia {
    _animacionMedia ??= const Duration(milliseconds: duracionAnimacionMedia);
    return _animacionMedia!;
  }

  static Duration? _animacionLenta;
  static Duration get animacionLenta {
    _animacionLenta ??= const Duration(milliseconds: duracionAnimacionLenta);
    return _animacionLenta!;
  }

  static const double radioDesenfoqueSombra = 12.0;
  static const double radioExtensionSombra = 0.0;
  static const double desplazamientoXSombra = 0.0;
  static const double desplazamientoYSombra = 4.0;

  static const double radioDesenfoqueSombraGrande = 20.0;
  static const double desplazamientoXSombraGrande = 0.0;
  static const double desplazamientoYSombraGrande = 8.0;

  static const double espaciadoGrilla = 16.0;
  static const double proporcionAspectoGrilla = 1.0;
  static const double proporcionAspectoGrillaAncha = 1.5;
  static const double proporcionAspectoGrillaAlta = 0.75;

  static TipoDispositivo obtenerTipoDispositivo(BuildContext context) {
    final ancho = MediaQuery.of(context).size.width;
    if (ancho < puntoCorteMovil) return TipoDispositivo.movil;
    if (ancho < puntoCorteTablet) return TipoDispositivo.tablet;
    return TipoDispositivo.escritorio;
  }

  static double obtenerPaddingResponsivo(BuildContext context) {
    switch (obtenerTipoDispositivo(context)) {
      case TipoDispositivo.movil:
        return paddingPantalla;
      case TipoDispositivo.tablet:
        return paddingPantalla * 1.5;
      case TipoDispositivo.escritorio:
        return paddingPantallaGrande;
    }
  }

  static double obtenerTextoResponsivo(
      BuildContext context, TamanoTexto tamano) {
    final factorEscala =
        obtenerTipoDispositivo(context) == TipoDispositivo.escritorio
            ? 1.2
            : 1.0;

    switch (tamano) {
      case TamanoTexto.extraSmall:
        return textoExtraSmall * factorEscala;
      case TamanoTexto.small:
        return textoSmall * factorEscala;
      case TamanoTexto.medium:
        return textoMedium * factorEscala;
      case TamanoTexto.large:
        return textoLarge * factorEscala;
      case TamanoTexto.extraLarge:
        return textoExtraLarge * factorEscala;
      case TamanoTexto.extraExtraLarge:
        return textoExtraExtraLarge * factorEscala;
      case TamanoTexto.display:
        return textoDisplay * factorEscala;
      case TamanoTexto.hero:
        return textoHero * factorEscala;
    }
  }

  static int obtenerColumnasResponsivas(BuildContext context,
      {int columnasBase = 2}) {
    switch (obtenerTipoDispositivo(context)) {
      case TipoDispositivo.movil:
        return columnasBase;
      case TipoDispositivo.tablet:
        return (columnasBase * 1.5).round();
      case TipoDispositivo.escritorio:
        return columnasBase * 2;
    }
  }

  static bool esPantallaPequena(BuildContext context) {
    return MediaQuery.of(context).size.width < puntoCorteMovil;
  }

  static bool esPantallaGrande(BuildContext context) {
    return MediaQuery.of(context).size.width >= puntoCorteTablet;
  }

  static EdgeInsets? _paddingTodoExtraSmall;
  static EdgeInsets get paddingTodoExtraSmall {
    _paddingTodoExtraSmall ??= const EdgeInsets.all(paddingExtraSmall);
    return _paddingTodoExtraSmall!;
  }

  static EdgeInsets? _paddingTodoSmall;
  static EdgeInsets get paddingTodoSmall {
    _paddingTodoSmall ??= const EdgeInsets.all(paddingSmall);
    return _paddingTodoSmall!;
  }

  static EdgeInsets? _paddingTodoMedium;
  static EdgeInsets get paddingTodoMedium {
    _paddingTodoMedium ??= const EdgeInsets.all(paddingMedium);
    return _paddingTodoMedium!;
  }

  static EdgeInsets? _paddingTodoLarge;
  static EdgeInsets get paddingTodoLarge {
    _paddingTodoLarge ??= const EdgeInsets.all(paddingLarge);
    return _paddingTodoLarge!;
  }

  static EdgeInsets? _paddingHorizontalMedium;
  static EdgeInsets get paddingHorizontalMedium {
    _paddingHorizontalMedium ??=
        const EdgeInsets.symmetric(horizontal: paddingMedium);
    return _paddingHorizontalMedium!;
  }

  static EdgeInsets? _paddingVerticalMedium;
  static EdgeInsets get paddingVerticalMedium {
    _paddingVerticalMedium ??=
        const EdgeInsets.symmetric(vertical: paddingMedium);
    return _paddingVerticalMedium!;
  }

  static BorderRadius? _radioSmall;
  static BorderRadius get radioSmall {
    _radioSmall ??= BorderRadius.circular(radioBotonPequeno);
    return _radioSmall!;
  }

  static BorderRadius? _radioMedium;
  static BorderRadius get radioMedium {
    _radioMedium ??= BorderRadius.circular(radioBoton);
    return _radioMedium!;
  }

  static BorderRadius? _radioLarge;
  static BorderRadius get radioLarge {
    _radioLarge ??= BorderRadius.circular(radioBotonGrande);
    return _radioLarge!;
  }

  static BorderRadius? _radioTarjetaNormal;
  static BorderRadius get radioTarjetaNormal {
    _radioTarjetaNormal ??= BorderRadius.circular(radioTarjeta);
    return _radioTarjetaNormal!;
  }

  static const SizedBox espacioExtraSmall =
      SizedBox(height: paddingExtraSmall, width: paddingExtraSmall);
  static const SizedBox espacioSmall =
      SizedBox(height: paddingSmall, width: paddingSmall);
  static const SizedBox espacioMedium =
      SizedBox(height: paddingMedium, width: paddingMedium);
  static const SizedBox espacioLarge =
      SizedBox(height: paddingLarge, width: paddingLarge);
  static const SizedBox espacioExtraLarge =
      SizedBox(height: paddingExtraLarge, width: paddingExtraLarge);

  static const SizedBox espacioVerticalExtraSmall =
      SizedBox(height: paddingExtraSmall);
  static const SizedBox espacioVerticalSmall = SizedBox(height: paddingSmall);
  static const SizedBox espacioVerticalMedium = SizedBox(height: paddingMedium);
  static const SizedBox espacioVerticalLarge = SizedBox(height: paddingLarge);
  static const SizedBox espacioVerticalExtraLarge =
      SizedBox(height: paddingExtraLarge);

  static const SizedBox espacioHorizontalExtraSmall =
      SizedBox(width: paddingExtraSmall);
  static const SizedBox espacioHorizontalSmall = SizedBox(width: paddingSmall);
  static const SizedBox espacioHorizontalMedium =
      SizedBox(width: paddingMedium);
  static const SizedBox espacioHorizontalLarge = SizedBox(width: paddingLarge);
  static const SizedBox espacioHorizontalExtraLarge =
      SizedBox(width: paddingExtraLarge);
}

enum TipoDispositivo { movil, tablet, escritorio }

enum TamanoTexto {
  extraSmall,
  small,
  medium,
  large,
  extraLarge,
  extraExtraLarge,
  display,
  hero
}
