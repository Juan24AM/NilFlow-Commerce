// lib/features/products/widgets/modal_detalle_producto.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/producto.dart';
import '../models/extensiones_producto.dart';
import '../../../core/constants/colores_app.dart';

class ModalDetalleProducto extends StatelessWidget {
  final Producto producto;

  const ModalDetalleProducto({
    super.key,
    required this.producto,
  });

  static void mostrar(BuildContext context, Producto producto) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ModalDetalleProducto(producto: producto),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tieneStockBajo = producto.tieneStockBajo;
    final sinStock = producto.sinStock;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: ColoresApp.textoTerciario,
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _obtenerColorEstado(),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Stack(
                children: [
                  Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.inventory_2,
                          size: 48,
                          color: _obtenerColorEstado(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        producto.nombre,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          _obtenerTextoEstado(),
                          style: TextStyle(
                            color: _obtenerColorEstado(),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close,
                          color: Colors.white, size: 28),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _construirTarjetaInfo(),
                    const SizedBox(height: 20),
                    _construirTarjetaStock(),
                    const SizedBox(height: 20),
                    _construirTarjetaPrecios(),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/editar-producto/${producto.id}');
                      },
                      icon: const Icon(Icons.edit, size: 24),
                      label: const Text(
                        'Editar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(
                            color: ColoresApp.principal, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/agregar-lote', extra: producto);
                      },
                      icon: const Icon(Icons.add_box, size: 24),
                      label: const Text(
                        'Agregar Stock',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColoresApp.exitoso,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetaInfo() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: ColoresApp.principal,
                  size: 24,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Información del Producto',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _construirFilaInfo(
              Icons.qr_code_2,
              'Código',
              producto.codigoParaMostrar,
            ),
            if (producto.codigoBarras?.isNotEmpty ?? false)
              _construirFilaInfo(
                Icons.barcode_reader,
                'Código de Barras',
                producto.codigoBarras!,
              ),
            if (producto.descripcion?.isNotEmpty ?? false)
              _construirFilaInfo(
                Icons.description,
                'Descripción',
                producto.descripcion!,
              ),
            _construirFilaInfo(
              Icons.category,
              'Categoría',
              producto.nombreCategoria ?? 'Sin categoría',
            ),
            _construirFilaInfo(
              Icons.straighten,
              'Unidad de Medida',
              producto.unidadMedidaParaMostrar,
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetaStock() {
    return Card(
      elevation: 2,
      color: _obtenerColorEstado().withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: _obtenerColorEstado().withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.inventory,
                  color: _obtenerColorEstado(),
                  size: 24,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Información de Stock',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _construirMetricaStock(
                    'Stock Actual',
                    '${producto.stockActualSeguro}',
                    producto.unidadMedidaParaMostrar,
                    _obtenerColorEstado(),
                    Icons.inventory_2,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _construirMetricaStock(
                    'Stock Mínimo',
                    '${producto.stockMinimoSeguro}',
                    producto.unidadMedidaParaMostrar,
                    ColoresApp.informacion,
                    Icons.trending_down,
                  ),
                ),
              ],
            ),
            if (producto.tieneStockBajo) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ColoresApp.advertencia.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: ColoresApp.advertencia.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning,
                      color: ColoresApp.advertencia,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'El stock está por debajo del mínimo recomendado',
                        style: TextStyle(
                          color: ColoresApp.advertencia,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetaPrecios() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.attach_money,
                  color: ColoresApp.exitoso,
                  size: 24,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Precios',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _construirFilaInfo(
              Icons.sell,
              'Precio de Venta',
              '\$${producto.precioVenta.toStringAsFixed(0)}',
              colorValor: ColoresApp.exitoso,
            ),
            if (producto.precioCosto != null)
              _construirFilaInfo(
                Icons.shopping_cart,
                'Precio de Costo',
                '\$${producto.precioCosto!.toStringAsFixed(0)}',
                colorValor: ColoresApp.informacion,
              ),
            if (producto.margenGanancia != null)
              _construirFilaInfo(
                Icons.trending_up,
                'Margen de Ganancia',
                producto.textoMargenGanancia,
                colorValor: ColoresApp.principal,
              ),
          ],
        ),
      ),
    );
  }

  Widget _construirFilaInfo(IconData icono, String etiqueta, String valor,
      {Color? colorValor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icono, size: 20, color: ColoresApp.textoTerciario),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiqueta,
                  style: const TextStyle(
                    fontSize: 14,
                    color: ColoresApp.textoSecundario,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colorValor ?? ColoresApp.textoPrincipal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirMetricaStock(
      String titulo, String valor, String unidad, Color color, IconData icono) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icono, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            valor,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            unidad,
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 12,
              color: ColoresApp.textoSecundario,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _obtenerColorEstado() {
    if (producto.sinStock) return ColoresApp.error;
    if (producto.tieneStockBajo) return ColoresApp.advertencia;
    return ColoresApp.exitoso;
  }

  String _obtenerTextoEstado() {
    if (producto.sinStock) return 'SIN STOCK';
    if (producto.tieneStockBajo) return 'STOCK BAJO';
    return 'STOCK DISPONIBLE';
  }
}
