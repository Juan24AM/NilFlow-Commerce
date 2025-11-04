// lib/features/inventory/widgets/tarjeta_inventario_producto.dart
import 'package:flutter/material.dart';
import '../../products/models/producto.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/constants/tamanos_app.dart';

class TarjetaInventarioProducto extends StatelessWidget {
  final Producto producto;
  final VoidCallback alTocar;
  final VoidCallback? alAgregarLote;

  const TarjetaInventarioProducto({
    super.key,
    required this.producto,
    required this.alTocar,
    this.alAgregarLote,
  });

  @override
  Widget build(BuildContext context) {
    final stockActual = producto.stockActual;
    final stockMinimo = producto.stockMinimo ?? 0;
    final esStockBajo = stockActual <= stockMinimo;
    final colorEstadoStock =
        _calcularColorEstadoStock(stockActual, stockMinimo);

    return Card(
      margin: const EdgeInsets.only(bottom: TamanosApp.paddingMedium),
      elevation: TamanosApp.elevacionTarjeta,
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(TamanosApp.radioTarjeta),
        child: Container(
          padding: const EdgeInsets.all(TamanosApp.paddingMedium),
          decoration: esStockBajo
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(TamanosApp.radioTarjeta),
                  border: Border.all(color: ColoresApp.advertencia, width: 2),
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _construirFilaPrincipal(
                stockActual: stockActual,
                stockMinimo: stockMinimo,
                colorEstadoStock: colorEstadoStock,
                esStockBajo: esStockBajo,
              ),
              const SizedBox(height: TamanosApp.paddingMedium),
              _construirFilaAcciones(stockMinimo: stockMinimo),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirFilaPrincipal({
    required int stockActual,
    required int stockMinimo,
    required Color colorEstadoStock,
    required bool esStockBajo,
  }) {
    return Row(
      children: [
        _IconoProducto(
          color: colorEstadoStock,
          icono: _calcularIconoEstadoStock(stockActual, stockMinimo),
        ),
        const SizedBox(width: TamanosApp.paddingMedium),
        Expanded(
          child: _InfoProducto(
            nombre: producto.nombre,
            codigo: _obtenerCodigoParaMostrar(),
            descripcion: producto.descripcion,
            esStockBajo: esStockBajo,
          ),
        ),
        _MostrarStock(
          stockActual: stockActual,
          unidadMedida: producto.unidadMedida ?? 'unidades',
          color: colorEstadoStock,
        ),
      ],
    );
  }

  Widget _construirFilaAcciones({required int stockMinimo}) {
    return Row(
      children: [
        Expanded(
          child: _InfoStockMinimo(stockMinimo: stockMinimo),
        ),
        _EtiquetaPrecio(precio: producto.precioVenta),
        const SizedBox(width: TamanosApp.paddingSmall),
        if (alAgregarLote != null)
          IconButton(
            onPressed: alAgregarLote,
            icon: const Icon(Icons.add_box),
            color: ColoresApp.principal,
            tooltip: 'Agregar Lote',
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

  String _obtenerCodigoParaMostrar() {
    return producto.codigoBarras?.isNotEmpty == true
        ? producto.codigoBarras!
        : 'ID-${producto.id}';
  }

  static Color _calcularColorEstadoStock(int stockActual, int stockMinimo) {
    if (stockActual <= 0) return ColoresApp.error;
    if (stockActual <= stockMinimo) return ColoresApp.advertencia;
    return ColoresApp.exitoso;
  }

  static IconData _calcularIconoEstadoStock(int stockActual, int stockMinimo) {
    if (stockActual <= 0) return Icons.remove_circle;
    if (stockActual <= stockMinimo) return Icons.warning;
    return Icons.inventory_2;
  }
}

class _IconoProducto extends StatelessWidget {
  final Color color;
  final IconData icono;

  const _IconoProducto({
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

class _InfoProducto extends StatelessWidget {
  final String nombre;
  final String codigo;
  final String? descripcion;
  final bool esStockBajo;

  const _InfoProducto({
    required this.nombre,
    required this.codigo,
    required this.descripcion,
    required this.esStockBajo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                nombre,
                style: const TextStyle(
                  fontSize: TamanosApp.textoLarge,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (esStockBajo) const _InsigniaStockBajo(),
          ],
        ),
        const SizedBox(height: TamanosApp.paddingExtraSmall),
        Text(
          'Código: $codigo',
          style: const TextStyle(
            fontSize: TamanosApp.textoMedium,
            color: ColoresApp.textoSecundario,
          ),
        ),
        if (descripcion != null && descripcion!.isNotEmpty) ...[
          const SizedBox(height: TamanosApp.paddingExtraSmall),
          Text(
            descripcion!,
            style: const TextStyle(
              fontSize: TamanosApp.textoSmall,
              color: ColoresApp.textoTerciario,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}

class _InsigniaStockBajo extends StatelessWidget {
  const _InsigniaStockBajo();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TamanosApp.paddingSmall,
        vertical: TamanosApp.paddingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: ColoresApp.advertencia,
        borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
      ),
      child: const Text(
        'STOCK BAJO',
        style: TextStyle(
          fontSize: TamanosApp.textoExtraSmall,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _MostrarStock extends StatelessWidget {
  final int stockActual;
  final String unidadMedida;
  final Color color;

  const _MostrarStock({
    required this.stockActual,
    required this.unidadMedida,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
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
            '$stockActual',
            style: TextStyle(
              fontSize: TamanosApp.textoExtraLarge,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: TamanosApp.paddingExtraSmall),
        Text(
          unidadMedida,
          style: const TextStyle(
            fontSize: TamanosApp.textoSmall,
            color: ColoresApp.textoTerciario,
          ),
        ),
      ],
    );
  }
}

class _InfoStockMinimo extends StatelessWidget {
  final int stockMinimo;

  const _InfoStockMinimo({required this.stockMinimo});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.trending_down,
          size: TamanosApp.iconoSmall,
          color: ColoresApp.textoTerciario,
        ),
        const SizedBox(width: TamanosApp.paddingExtraSmall),
        Text(
          'Mín: $stockMinimo',
          style: const TextStyle(
            fontSize: TamanosApp.textoSmall,
            color: ColoresApp.textoTerciario,
          ),
        ),
      ],
    );
  }
}

class _EtiquetaPrecio extends StatelessWidget {
  final double precio;

  const _EtiquetaPrecio({required this.precio});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TamanosApp.paddingSmall,
        vertical: TamanosApp.paddingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: ColoresApp.exitoso.withOpacity(0.1),
        borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
      ),
      child: Text(
        '\$${precio.toStringAsFixed(2)}',
        style: const TextStyle(
          fontSize: TamanosApp.textoSmall,
          color: ColoresApp.exitoso,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
