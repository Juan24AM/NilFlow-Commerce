// lib/features/inventory/widgets/widget_alertas_inventario.dart
import 'package:flutter/material.dart';
import '../../products/models/producto.dart';
import '../../products/models/lote.dart';
import '../../products/models/extensiones_producto.dart';
import '../../products/models/extensiones_lote.dart';
import '../../../core/constants/colores_app.dart';

class WidgetAlertasInventario extends StatelessWidget {
  final List<Producto> productosStockBajo;
  final List<Lote> lotesVencidos;
  final List<Lote> lotesPorVencer;
  final VoidCallback? alVerInventario;
  final Function(Producto)? alTocarProducto;
  final Function(Lote)? alTocarLote;

  const WidgetAlertasInventario({
    super.key,
    this.productosStockBajo = const [],
    this.lotesVencidos = const [],
    this.lotesPorVencer = const [],
    this.alVerInventario,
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

    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: ColoresApp.advertencia, width: 2),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: ColoresApp.advertencia.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _construirEncabezado(totalAlertas),
              const SizedBox(height: 20),
              if (productosStockBajo.isNotEmpty) _construirSeccionStockBajo(),
              if (lotesVencidos.isNotEmpty) ...[
                if (productosStockBajo.isNotEmpty) const SizedBox(height: 16),
                _construirSeccionVencidos(),
              ],
              if (lotesPorVencer.isNotEmpty) ...[
                if (productosStockBajo.isNotEmpty || lotesVencidos.isNotEmpty)
                  const SizedBox(height: 16),
                _construirSeccionPorVencer(),
              ],
              const SizedBox(height: 20),
              _construirBotonAccion(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirEncabezado(int totalAlertas) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ColoresApp.advertencia.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.warning,
            color: ColoresApp.advertencia,
            size: 32,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '¡Atención Requerida!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$totalAlertas ${totalAlertas == 1 ? 'producto necesita' : 'productos necesitan'} tu atención',
                style: const TextStyle(
                  fontSize: 16,
                  color: ColoresApp.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _construirSeccionStockBajo() {
    return _SeccionAlerta(
      titulo: 'Stock Bajo',
      subtitulo:
          '${productosStockBajo.length} ${productosStockBajo.length == 1 ? 'producto' : 'productos'}',
      icono: Icons.trending_down,
      color: ColoresApp.advertencia,
      elementos: productosStockBajo
          .take(3)
          .map(
            (producto) => _ElementoAlerta(
              titulo: producto.nombre,
              subtitulo:
                  'Stock: ${producto.stockActual} (mín: ${producto.stockMinimo ?? 0})',
              alTocar: alTocarProducto != null
                  ? () => alTocarProducto!(producto)
                  : null,
            ),
          )
          .toList(),
      conteoMostrarMas:
          productosStockBajo.length > 3 ? productosStockBajo.length - 3 : 0,
    );
  }

  Widget _construirSeccionVencidos() {
    return _SeccionAlerta(
      titulo: 'Productos Vencidos',
      subtitulo:
          '${lotesVencidos.length} ${lotesVencidos.length == 1 ? 'lote vencido' : 'lotes vencidos'}',
      icono: Icons.dangerous,
      color: ColoresApp.error,
      elementos: lotesVencidos
          .take(3)
          .map(
            (lote) => _ElementoAlerta(
              titulo: lote.nombreProducto ?? 'Producto',
              subtitulo:
                  'Lote: ${lote.numeroLote ?? lote.codigoLoteInterno ?? 'SIN-NUMERO'} - ${lote.cantidadActual} unidades',
              alTocar: alTocarLote != null ? () => alTocarLote!(lote) : null,
            ),
          )
          .toList(),
      conteoMostrarMas: lotesVencidos.length > 3 ? lotesVencidos.length - 3 : 0,
    );
  }

  Widget _construirSeccionPorVencer() {
    return _SeccionAlerta(
      titulo: 'Por Vencer Pronto',
      subtitulo:
          '${lotesPorVencer.length} ${lotesPorVencer.length == 1 ? 'lote vence' : 'lotes vencen'} en 7 días',
      icono: Icons.schedule,
      color: ColoresApp.acento,
      elementos: lotesPorVencer
          .take(3)
          .map(
            (lote) => _ElementoAlerta(
              titulo: lote.nombreProducto ?? 'Producto',
              subtitulo:
                  'Lote: ${lote.numeroLote ?? lote.codigoLoteInterno ?? 'SIN-NUMERO'} - ${lote.diasParaVencer} días',
              alTocar: alTocarLote != null ? () => alTocarLote!(lote) : null,
            ),
          )
          .toList(),
      conteoMostrarMas:
          lotesPorVencer.length > 3 ? lotesPorVencer.length - 3 : 0,
    );
  }

  Widget _construirBotonAccion() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: alVerInventario,
        icon: const Icon(Icons.inventory, size: 24),
        label: const Text(
          'Ver Mi Inventario',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: ColoresApp.principal,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _SeccionAlerta extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final Color color;
  final List<Widget> elementos;
  final int conteoMostrarMas;

  const _SeccionAlerta({
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.color,
    required this.elementos,
    this.conteoMostrarMas = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, color: color, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Text(
                      subtitulo,
                      style: const TextStyle(
                        fontSize: 14,
                        color: ColoresApp.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (elementos.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...elementos,
          ],
          if (conteoMostrarMas > 0) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Y $conteoMostrarMas más...',
                style: TextStyle(
                  fontSize: 14,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ElementoAlerta extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final VoidCallback? alTocar;

  const _ElementoAlerta({
    required this.titulo,
    required this.subtitulo,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ColoresApp.fondo,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: ColoresApp.textoPrincipal,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitulo,
                        style: const TextStyle(
                          fontSize: 14,
                          color: ColoresApp.textoSecundario,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (alTocar != null)
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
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

class AlertaPanelInventario extends StatelessWidget {
  final int conteoStockBajo;
  final int conteoVencidos;
  final int conteoPorVencer;
  final VoidCallback? alTocar;

  const AlertaPanelInventario({
    super.key,
    required this.conteoStockBajo,
    required this.conteoVencidos,
    required this.conteoPorVencer,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final totalAlertas = conteoStockBajo + conteoVencidos + conteoPorVencer;

    if (totalAlertas == 0) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: ColoresApp.advertencia, width: 2),
      ),
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: ColoresApp.advertencia.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ColoresApp.advertencia.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.warning,
                  color: ColoresApp.advertencia,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Inventario Necesita Atención',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: ColoresApp.textoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _construirTextoAlerta(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: ColoresApp.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: ColoresApp.textoTerciario,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _construirTextoAlerta() {
    final alertas = <String>[];

    if (conteoStockBajo > 0) {
      alertas.add('$conteoStockBajo stock bajo');
    }
    if (conteoVencidos > 0) {
      alertas.add('$conteoVencidos vencidos');
    }
    if (conteoPorVencer > 0) {
      alertas.add('$conteoPorVencer por vencer');
    }

    return alertas.join(', ');
  }
}
