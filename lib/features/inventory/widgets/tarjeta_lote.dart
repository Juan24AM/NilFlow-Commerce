// lib/features/inventory/widgets/tarjeta_lote.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../products/models/lote.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/constants/tamanos_app.dart';

class TarjetaLote extends StatelessWidget {
  final Lote lote;
  final VoidCallback alTocar;
  final VoidCallback? alAjustar;
  final bool mostrarNombreProducto;

  static final DateFormat _formatoFecha = DateFormat('dd/MM/yyyy');

  const TarjetaLote({
    super.key,
    required this.lote,
    required this.alTocar,
    this.alAjustar,
    this.mostrarNombreProducto = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorEstado = _obtenerColorEstado();
    final debeResaltar = _debeResaltar();
    final deberaMostrarInsignia = _deberaMostrarInsigniaUrgente();

    return Card(
      margin: const EdgeInsets.only(bottom: TamanosApp.paddingMedium),
      elevation: TamanosApp.elevacionTarjeta,
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(TamanosApp.radioTarjeta),
        child: Container(
          padding: const EdgeInsets.all(TamanosApp.paddingMedium),
          decoration: debeResaltar
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(TamanosApp.radioTarjeta),
                  border: Border.all(color: colorEstado, width: 2),
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _construirFilaPrincipal(colorEstado, deberaMostrarInsignia),
              const SizedBox(height: TamanosApp.paddingMedium),
              _construirFilaVencimiento(),
              if (lote.observaciones != null && lote.observaciones!.isNotEmpty)
                _construirSeccionNotas(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirFilaPrincipal(
      Color colorEstado, bool deberaMostrarInsignia) {
    return Row(
      children: [
        _IconoEstado(
          color: colorEstado,
          icono: _obtenerIconoEstado(),
        ),
        const SizedBox(width: TamanosApp.paddingMedium),
        Expanded(
          child: _InfoLote(
            nombreProducto: mostrarNombreProducto ? lote.nombreProducto : null,
            numeroLote: lote.numeroLote ?? lote.codigoLoteInterno ?? '',
            fechaIngreso: lote.fechaIngreso != null
                ? _formatoFecha.format(lote.fechaIngreso!)
                : 'Fecha no disponible',
            deberaMostrarInsignia: deberaMostrarInsignia,
            textoInsignia:
                deberaMostrarInsignia ? _obtenerTextoInsigniaUrgente() : '',
            colorInsignia: colorEstado,
          ),
        ),
        _MostrarCantidad(
          cantidadActual: lote.cantidadActual,
          cantidadInicial: lote.cantidadInicial,
          tieneStock: lote.cantidadActual > 0,
        ),
      ],
    );
  }

  Widget _construirFilaVencimiento() {
    final colorVencimiento = _obtenerColorVencimiento();
    final textoVencimiento = _obtenerTextoVencimiento();

    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Icon(
                Icons.schedule,
                size: TamanosApp.iconoSmall,
                color: colorVencimiento,
              ),
              const SizedBox(width: TamanosApp.paddingExtraSmall),
              Expanded(
                child: Text(
                  textoVencimiento,
                  style: TextStyle(
                    fontSize: TamanosApp.textoSmall,
                    color: colorVencimiento,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (alAjustar != null && lote.cantidadActual > 0)
          IconButton(
            onPressed: alAjustar,
            icon: const Icon(Icons.edit),
            color: ColoresApp.acento,
            tooltip: 'Ajustar Stock',
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
          ),
        const Icon(
          Icons.arrow_forward_ios,
          size: TamanosApp.iconoSmall,
          color: ColoresApp.textoTerciario,
        ),
      ],
    );
  }

  Widget _construirSeccionNotas() {
    return Padding(
      padding: const EdgeInsets.only(top: TamanosApp.paddingSmall),
      child: _CajaNotas(notas: lote.observaciones!),
    );
  }

  Color _obtenerColorEstado() {
    if (lote.cantidadActual <= 0 || lote.estaVencido) return ColoresApp.error;
    if (lote.proximoAVencer) return ColoresApp.advertencia;
    return ColoresApp.exitoso;
  }

  IconData _obtenerIconoEstado() {
    if (lote.cantidadActual <= 0) return Icons.remove_circle;
    if (lote.estaVencido) return Icons.dangerous;
    if (lote.proximoAVencer) return Icons.warning;
    return Icons.batch_prediction;
  }

  bool _debeResaltar() => lote.estaVencido || lote.proximoAVencer;

  bool _deberaMostrarInsigniaUrgente() =>
      (lote.estaVencido || lote.proximoAVencer) && lote.cantidadActual > 0;

  String _obtenerTextoInsigniaUrgente() {
    if (lote.estaVencido) return 'VENCIDO';
    if (lote.proximoAVencer) return 'POR VENCER';
    return '';
  }

  Color _obtenerColorVencimiento() {
    if (lote.fechaVencimiento == null) return ColoresApp.textoTerciario;
    if (lote.estaVencido) return ColoresApp.error;
    if (lote.proximoAVencer) return ColoresApp.advertencia;
    return ColoresApp.textoSecundario;
  }

  String _obtenerTextoVencimiento() {
    if (lote.fechaVencimiento == null) {
      return 'Sin fecha de vencimiento';
    }

    if (lote.estaVencido) {
      return 'Vencido el ${_formatoFecha.format(lote.fechaVencimiento!)}';
    }

    if (lote.proximoAVencer) {
      final dias = lote.fechaVencimiento!.difference(DateTime.now()).inDays;
      switch (dias) {
        case 0:
          return 'Vence hoy';
        case 1:
          return 'Vence mañana';
        default:
          return 'Vence en $dias días';
      }
    }

    return 'Vence ${_formatoFecha.format(lote.fechaVencimiento!)}';
  }
}

class _IconoEstado extends StatelessWidget {
  final Color color;
  final IconData icono;

  const _IconoEstado({
    required this.color,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(TamanosApp.paddingMedium),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
      ),
      child: Icon(
        icono,
        size: TamanosApp.iconoLarge,
        color: color,
      ),
    );
  }
}

class _InfoLote extends StatelessWidget {
  final String? nombreProducto;
  final String numeroLote;
  final String fechaIngreso;
  final bool deberaMostrarInsignia;
  final String textoInsignia;
  final Color colorInsignia;

  const _InfoLote({
    required this.nombreProducto,
    required this.numeroLote,
    required this.fechaIngreso,
    required this.deberaMostrarInsignia,
    required this.textoInsignia,
    required this.colorInsignia,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (nombreProducto != null) ...[
          Text(
            nombreProducto!,
            style: const TextStyle(
              fontSize: TamanosApp.textoLarge,
              fontWeight: FontWeight.bold,
              color: ColoresApp.textoPrincipal,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: TamanosApp.paddingExtraSmall),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                'Lote: $numeroLote',
                style: const TextStyle(
                  fontSize: TamanosApp.textoMedium,
                  fontWeight: FontWeight.w600,
                  color: ColoresApp.textoSecundario,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (deberaMostrarInsignia)
              _InsigniaUrgente(
                texto: textoInsignia,
                color: colorInsignia,
              ),
          ],
        ),
        const SizedBox(height: TamanosApp.paddingExtraSmall),
        Text(
          'Ingreso: $fechaIngreso',
          style: const TextStyle(
            fontSize: TamanosApp.textoSmall,
            color: ColoresApp.textoTerciario,
          ),
        ),
      ],
    );
  }
}

class _InsigniaUrgente extends StatelessWidget {
  final String texto;
  final Color color;

  const _InsigniaUrgente({
    required this.texto,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TamanosApp.paddingSmall,
        vertical: TamanosApp.paddingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: TamanosApp.textoExtraSmall,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _MostrarCantidad extends StatelessWidget {
  final int cantidadActual;
  final int cantidadInicial;
  final bool tieneStock;

  const _MostrarCantidad({
    required this.cantidadActual,
    required this.cantidadInicial,
    required this.tieneStock,
  });

  @override
  Widget build(BuildContext context) {
    final color = tieneStock ? ColoresApp.exitoso : ColoresApp.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: TamanosApp.paddingMedium,
            vertical: TamanosApp.paddingSmall,
          ),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
            border: Border.all(
              color: color.withOpacity(0.3),
            ),
          ),
          child: Text(
            '$cantidadActual',
            style: TextStyle(
              fontSize: TamanosApp.textoExtraLarge,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: TamanosApp.paddingExtraSmall),
        Text(
          'de $cantidadInicial',
          style: const TextStyle(
            fontSize: TamanosApp.textoSmall,
            color: ColoresApp.textoTerciario,
          ),
        ),
      ],
    );
  }
}

class _CajaNotas extends StatelessWidget {
  final String notas;

  const _CajaNotas({required this.notas});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(TamanosApp.paddingSmall),
      decoration: BoxDecoration(
        color: ColoresApp.fondo,
        borderRadius: BorderRadius.circular(TamanosApp.radioInput),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.note,
            size: TamanosApp.iconoSmall,
            color: ColoresApp.textoTerciario,
          ),
          const SizedBox(width: TamanosApp.paddingExtraSmall),
          Expanded(
            child: Text(
              notas,
              style: const TextStyle(
                fontSize: TamanosApp.textoSmall,
                color: ColoresApp.textoSecundario,
                fontStyle: FontStyle.italic,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
