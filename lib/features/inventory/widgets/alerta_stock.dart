// lib/features/inventory/widgets/alerta_stock.dart
import 'package:flutter/material.dart';
import '../../products/models/producto.dart';
import '../../products/models/lote.dart';
import '../../products/models/extensiones_lote.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/constants/tamanos_app.dart';

class AlertaStock extends StatelessWidget {
  final List<Producto> productosStockBajo;
  final List<Lote> lotesVencidos;
  final List<Lote> lotesPorVencer;
  final VoidCallback? alVerTodo;
  final Function(Producto)? alTocarProducto;
  final Function(Lote)? alTocarLote;

  static const int _maxElementosPorSeccion = 3;
  static const int _maxElementosVisibles = 9;

  const AlertaStock({
    super.key,
    this.productosStockBajo = const [],
    this.lotesVencidos = const [],
    this.lotesPorVencer = const [],
    this.alVerTodo,
    this.alTocarProducto,
    this.alTocarLote,
  });

  @override
  Widget build(BuildContext context) {
    final totalAlertas = productosStockBajo.length +
        lotesVencidos.length +
        lotesPorVencer.length;

    if (totalAlertas == 0) {
      return const SizedBox.shrink();
    }

    final mostrarResumen = totalAlertas > _maxElementosVisibles;
    final alertasRestantes = totalAlertas - _maxElementosVisibles;

    return Card(
      margin: const EdgeInsets.all(TamanosApp.paddingMedium),
      color: ColoresApp.advertencia.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(TamanosApp.paddingMedium),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _EncabezadoAlerta(alVerTodo: alVerTodo),
            const SizedBox(height: TamanosApp.paddingMedium),
            ..._construirSeccionesAlerta(),
            if (mostrarResumen)
              _ResumenAlerta(conteoRestante: alertasRestantes),
          ],
        ),
      ),
    );
  }

  List<Widget> _construirSeccionesAlerta() {
    final secciones = <Widget>[];

    if (productosStockBajo.isNotEmpty) {
      secciones.add(
        _SeccionAlerta(
          titulo: 'Productos con Stock Bajo',
          icono: Icons.trending_down,
          color: ColoresApp.advertencia,
          conteo: productosStockBajo.length,
          elementos: _construirElementosProducto(
              productosStockBajo.take(_maxElementosPorSeccion)),
        ),
      );
      secciones.add(const SizedBox(height: TamanosApp.paddingMedium));
    }

    if (lotesVencidos.isNotEmpty) {
      secciones.add(
        _SeccionAlerta(
          titulo: 'Lotes Vencidos',
          icono: Icons.dangerous,
          color: ColoresApp.error,
          conteo: lotesVencidos.length,
          elementos: _construirElementosLotesVencidos(
              lotesVencidos.take(_maxElementosPorSeccion)),
        ),
      );
      secciones.add(const SizedBox(height: TamanosApp.paddingMedium));
    }

    if (lotesPorVencer.isNotEmpty) {
      secciones.add(
        _SeccionAlerta(
          titulo: 'Lotes por Vencer (7 días)',
          icono: Icons.schedule,
          color: ColoresApp.acento,
          conteo: lotesPorVencer.length,
          elementos: _construirElementosLotesPorVencer(
              lotesPorVencer.take(_maxElementosPorSeccion)),
        ),
      );
    }

    if (secciones.isNotEmpty && secciones.last is SizedBox) {
      secciones.removeLast();
    }

    return secciones;
  }

  List<Widget> _construirElementosProducto(Iterable<Producto> productos) {
    return productos
        .map((producto) => _ElementoAlerta(
              key: ValueKey('producto-${producto.id}'),
              titulo: producto.nombre,
              subtitulo:
                  'Stock: ${producto.stockActual} (mín: ${producto.stockMinimo ?? 0})',
              icono: Icons.inventory_2,
              color: ColoresApp.advertencia,
              alTocar: alTocarProducto != null
                  ? () => alTocarProducto!(producto)
                  : null,
            ))
        .toList();
  }

  List<Widget> _construirElementosLotesVencidos(Iterable<Lote> lotes) {
    return lotes
        .map((lote) => _ElementoAlerta(
              key: ValueKey('vencido-${lote.id}'),
              titulo: lote.nombreProducto ?? 'Producto',
              subtitulo:
                  'Lote: ${lote.numeroLote ?? lote.codigoLoteInterno ?? 'SIN-NUMERO'} - Stock: ${lote.cantidadActual}',
              icono: Icons.batch_prediction,
              color: ColoresApp.error,
              alTocar: alTocarLote != null ? () => alTocarLote!(lote) : null,
            ))
        .toList();
  }

  List<Widget> _construirElementosLotesPorVencer(Iterable<Lote> lotes) {
    return lotes
        .map((lote) => _ElementoAlerta(
              key: ValueKey('por-vencer-${lote.id}'),
              titulo: lote.nombreProducto ?? 'Producto',
              subtitulo:
                  'Lote: ${lote.numeroLote ?? lote.codigoLoteInterno ?? 'SIN-NUMERO'} - Vence en ${lote.diasParaVencer} días',
              icono: Icons.batch_prediction,
              color: ColoresApp.acento,
              alTocar: alTocarLote != null ? () => alTocarLote!(lote) : null,
            ))
        .toList();
  }
}

class _EncabezadoAlerta extends StatelessWidget {
  final VoidCallback? alVerTodo;

  const _EncabezadoAlerta({this.alVerTodo});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(TamanosApp.paddingSmall),
          decoration: BoxDecoration(
            color: ColoresApp.advertencia.withOpacity(0.1),
            borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
          ),
          child: const Icon(
            Icons.warning,
            color: ColoresApp.advertencia,
            size: TamanosApp.iconoMedium,
          ),
        ),
        const SizedBox(width: TamanosApp.paddingMedium),
        const Expanded(
          child: Text(
            'Alertas de Inventario',
            style: TextStyle(
              fontSize: TamanosApp.textoLarge,
              fontWeight: FontWeight.bold,
              color: ColoresApp.textoPrincipal,
            ),
          ),
        ),
        if (alVerTodo != null)
          TextButton(
            onPressed: alVerTodo,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: TamanosApp.paddingMedium,
                vertical: TamanosApp.paddingSmall,
              ),
            ),
            child: const Text(
              'Ver Todo',
              style: TextStyle(
                fontSize: TamanosApp.textoMedium,
                color: ColoresApp.principal,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class _SeccionAlerta extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final Color color;
  final int conteo;
  final List<Widget> elementos;

  const _SeccionAlerta({
    required this.titulo,
    required this.icono,
    required this.color,
    required this.conteo,
    required this.elementos,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icono, color: color, size: TamanosApp.iconoMedium),
            const SizedBox(width: TamanosApp.paddingSmall),
            Text(
              titulo,
              style: TextStyle(
                fontSize: TamanosApp.textoMedium,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(width: TamanosApp.paddingSmall),
            _InsigniaConteo(conteo: conteo, color: color),
          ],
        ),
        const SizedBox(height: TamanosApp.paddingSmall),
        ...elementos,
      ],
    );
  }
}

class _InsigniaConteo extends StatelessWidget {
  final int conteo;
  final Color color;

  const _InsigniaConteo({
    required this.conteo,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TamanosApp.paddingSmall,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
      ),
      child: Text(
        conteo.toString(),
        style: const TextStyle(
          fontSize: TamanosApp.textoSmall,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ElementoAlerta extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final Color color;
  final VoidCallback? alTocar;

  const _ElementoAlerta({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.color,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: TamanosApp.paddingSmall),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(TamanosApp.radioInput),
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(TamanosApp.radioInput),
          child: Container(
            padding: const EdgeInsets.all(TamanosApp.paddingMedium),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(TamanosApp.radioInput),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(icono, color: color, size: TamanosApp.iconoMedium),
                const SizedBox(width: TamanosApp.paddingMedium),
                Expanded(
                  child:
                      _ContenidoElemento(titulo: titulo, subtitulo: subtitulo),
                ),
                if (alTocar != null)
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: TamanosApp.iconoSmall,
                    color: ColoresApp.textoTerciario,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContenidoElemento extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  const _ContenidoElemento({
    required this.titulo,
    required this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontSize: TamanosApp.textoMedium,
            fontWeight: FontWeight.w600,
            color: ColoresApp.textoPrincipal,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          subtitulo,
          style: const TextStyle(
            fontSize: TamanosApp.textoSmall,
            color: ColoresApp.textoSecundario,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _ResumenAlerta extends StatelessWidget {
  final int conteoRestante;

  const _ResumenAlerta({required this.conteoRestante});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: TamanosApp.paddingMedium),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(TamanosApp.paddingMedium),
        decoration: BoxDecoration(
          color: ColoresApp.informacion.withOpacity(0.1),
          borderRadius: BorderRadius.circular(TamanosApp.radioInput),
        ),
        child: Text(
          'Y $conteoRestante alertas más...',
          style: const TextStyle(
            fontSize: TamanosApp.textoMedium,
            color: ColoresApp.informacion,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
