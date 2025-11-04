// lib/core/widgets/widget_carga.dart
import 'package:flutter/material.dart';
import '../constants/colores_app.dart';
import '../constants/tamanos_app.dart';

class WidgetCarga extends StatelessWidget {
  final String? mensaje;
  final double tamano;
  final Color? color;
  final bool mostrarFondo;

  const WidgetCarga({
    super.key,
    this.mensaje,
    this.tamano = 50.0,
    this.color,
    this.mostrarFondo = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget contenido = Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: tamano,
            height: tamano,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              valueColor: AlwaysStoppedAnimation<Color>(
                color ?? ColoresApp.principal,
              ),
            ),
          ),
          if (mensaje != null) ...[
            const SizedBox(height: TamanosApp.paddingLarge),
            Text(
              mensaje!,
              style: const TextStyle(
                fontSize: TamanosApp.textoLarge,
                color: ColoresApp.textoSecundario,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );

    if (mostrarFondo) {
      return Container(
        color: Colors.white.withOpacity(0.8),
        child: contenido,
      );
    }

    return contenido;
  }
}

class WidgetCargaLineal extends StatelessWidget {
  final String? mensaje;
  final double? valor;
  final Color? color;
  final Color? colorFondo;

  const WidgetCargaLineal({
    super.key,
    this.mensaje,
    this.valor,
    this.color,
    this.colorFondo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (mensaje != null) ...[
          Text(
            mensaje!,
            style: const TextStyle(
              fontSize: TamanosApp.textoMedium,
              color: ColoresApp.textoSecundario,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: TamanosApp.paddingMedium),
        ],
        LinearProgressIndicator(
          value: valor,
          backgroundColor: colorFondo ?? ColoresApp.borde,
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? ColoresApp.principal,
          ),
          minHeight: TamanosApp.alturaIndicadorProgreso,
        ),
      ],
    );
  }
}

class WidgetCargaCompacto extends StatelessWidget {
  final String? mensaje;
  final double tamanoIcono;
  final bool horizontal;

  const WidgetCargaCompacto({
    super.key,
    this.mensaje,
    this.tamanoIcono = 20.0,
    this.horizontal = true,
  });

  @override
  Widget build(BuildContext context) {
    final indicador = SizedBox(
      width: tamanoIcono,
      height: tamanoIcono,
      child: const CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(ColoresApp.principal),
      ),
    );

    if (mensaje == null) {
      return indicador;
    }

    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicador,
          const SizedBox(width: TamanosApp.paddingSmall),
          Text(
            mensaje!,
            style: const TextStyle(
              fontSize: TamanosApp.textoSmall,
              color: ColoresApp.textoSecundario,
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        indicador,
        const SizedBox(height: TamanosApp.paddingExtraSmall),
        Text(
          mensaje!,
          style: const TextStyle(
            fontSize: TamanosApp.textoSmall,
            color: ColoresApp.textoSecundario,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class WidgetCargaPulsante extends StatefulWidget {
  final String? mensaje;
  final double tamano;
  final Color? color;
  final Duration duracion;

  const WidgetCargaPulsante({
    super.key,
    this.mensaje,
    this.tamano = 60.0,
    this.color,
    this.duracion = const Duration(seconds: 1),
  });

  @override
  State<WidgetCargaPulsante> createState() => _EstadoWidgetCargaPulsante();
}

class _EstadoWidgetCargaPulsante extends State<WidgetCargaPulsante>
    with SingleTickerProviderStateMixin {
  late AnimationController _controlador;
  late Animation<double> _animacion;

  @override
  void initState() {
    super.initState();
    _controlador = AnimationController(
      duration: widget.duracion,
      vsync: this,
    );
    _animacion = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _controlador,
      curve: Curves.easeInOut,
    ));

    _controlador.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _animacion,
            builder: (context, child) {
              return Transform.scale(
                scale: _animacion.value,
                child: Container(
                  width: widget.tamano,
                  height: widget.tamano,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        (widget.color ?? ColoresApp.principal).withOpacity(0.8),
                  ),
                  child: Icon(
                    Icons.refresh,
                    color: Colors.white,
                    size: widget.tamano * 0.4,
                  ),
                ),
              );
            },
          ),
          if (widget.mensaje != null) ...[
            const SizedBox(height: TamanosApp.paddingLarge),
            Text(
              widget.mensaje!,
              style: const TextStyle(
                fontSize: TamanosApp.textoLarge,
                color: ColoresApp.textoSecundario,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class WidgetCargaEsqueleto extends StatefulWidget {
  final double ancho;
  final double alto;
  final BorderRadius? radio;

  const WidgetCargaEsqueleto({
    super.key,
    this.ancho = double.infinity,
    this.alto = 20.0,
    this.radio,
  });

  @override
  State<WidgetCargaEsqueleto> createState() => _EstadoWidgetCargaEsqueleto();
}

class _EstadoWidgetCargaEsqueleto extends State<WidgetCargaEsqueleto>
    with SingleTickerProviderStateMixin {
  late AnimationController _controlador;
  late Animation<double> _animacion;

  @override
  void initState() {
    super.initState();
    _controlador = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animacion = Tween<double>(
      begin: -1.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controlador,
      curve: Curves.easeInOut,
    ));

    _controlador.repeat();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.ancho,
      height: widget.alto,
      decoration: BoxDecoration(
        borderRadius: widget.radio ?? BorderRadius.circular(4),
        color: ColoresApp.borde.withOpacity(0.1),
      ),
      child: AnimatedBuilder(
        animation: _animacion,
        builder: (context, child) {
          return ClipRRect(
            borderRadius: widget.radio ?? BorderRadius.circular(4),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    color: ColoresApp.borde.withOpacity(0.3),
                  ),
                ),
                Positioned(
                  left: widget.ancho * _animacion.value,
                  child: Container(
                    width: widget.ancho * 0.3,
                    height: widget.alto,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withOpacity(0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class OverlayCarga extends StatelessWidget {
  final Widget hijo;
  final bool estaCargando;
  final String? mensajeCarga;
  final Color? colorFondo;

  const OverlayCarga({
    super.key,
    required this.hijo,
    required this.estaCargando,
    this.mensajeCarga,
    this.colorFondo,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        hijo,
        if (estaCargando)
          Positioned.fill(
            child: Container(
              color: (colorFondo ?? Colors.black).withOpacity(0.5),
              child: WidgetCarga(
                mensaje: mensajeCarga,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}

class ListaCargaEsqueleto extends StatelessWidget {
  final int cantidad;
  final double alturaItem;
  final EdgeInsets? relleno;

  const ListaCargaEsqueleto({
    super.key,
    this.cantidad = 5,
    this.alturaItem = 80.0,
    this.relleno,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: relleno ?? const EdgeInsets.all(TamanosApp.paddingMedium),
      itemCount: cantidad,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: TamanosApp.paddingSmall),
          child: Row(
            children: [
              WidgetCargaEsqueleto(
                ancho: 60,
                alto: 60,
                radio: BorderRadius.circular(8),
              ),
              const SizedBox(width: TamanosApp.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WidgetCargaEsqueleto(
                      ancho: double.infinity,
                      alto: 16,
                      radio: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: TamanosApp.paddingExtraSmall),
                    WidgetCargaEsqueleto(
                      ancho: 150,
                      alto: 14,
                      radio: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: TamanosApp.paddingExtraSmall),
                    WidgetCargaEsqueleto(
                      ancho: 100,
                      alto: 12,
                      radio: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
