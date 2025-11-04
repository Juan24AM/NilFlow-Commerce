// lib/features/products/widgets/hoja_detalles_producto.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/producto.dart';
import '../models/extensiones_producto.dart';
import '../providers/proveedor_productos.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/constants/tamanos_app.dart';
import '../../../core/providers/proveedor_idioma.dart';

class HojaDetallesProducto extends StatelessWidget {
  final Producto producto;
  final ProveedorIdioma proveedorIdioma;

  const HojaDetallesProducto({
    super.key,
    required this.producto,
    required this.proveedorIdioma,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: ColoresApp.fondoTarjeta,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(TamanosApp.radioTarjeta * 2),
            topRight: Radius.circular(TamanosApp.radioTarjeta * 2),
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: TamanosApp.paddingMedium),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ColoresApp.textoTerciario,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _construirCabecera(context),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(TamanosApp.paddingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _construirSeccionInfo(),
                    const SizedBox(height: TamanosApp.paddingLarge),
                    _construirSeccionStock(),
                    const SizedBox(height: TamanosApp.paddingLarge),
                    _construirSeccionLotes(context),
                    const SizedBox(height: TamanosApp.paddingLarge),
                    _construirBotonesAccion(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirCabecera(BuildContext context) {
    final estadoStock = _obtenerEstadoStock();

    return Container(
      padding: const EdgeInsets.all(TamanosApp.paddingLarge),
      decoration: BoxDecoration(
        color: estadoStock.colorFondo,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(TamanosApp.radioTarjeta * 2),
          topRight: Radius.circular(TamanosApp.radioTarjeta * 2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(TamanosApp.paddingMedium),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
            ),
            child: Icon(
              Icons.inventory_2,
              size: TamanosApp.iconoExtraLarge,
              color: estadoStock.colorIcono,
            ),
          ),
          const SizedBox(width: TamanosApp.paddingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: const TextStyle(
                    fontSize: TamanosApp.textoExtraLarge,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: TamanosApp.paddingExtraSmall),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TamanosApp.paddingSmall,
                    vertical: TamanosApp.paddingExtraSmall,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius:
                        BorderRadius.circular(TamanosApp.radioContenedor),
                  ),
                  child: Text(
                    estadoStock.textoEstado,
                    style: const TextStyle(
                      fontSize: TamanosApp.textoSmall,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionInfo() {
    final formatoMoneda = NumberFormat.currency(locale: 'es_CO', symbol: '\$');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(TamanosApp.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _construirTituloSeccion(
                proveedorIdioma.traducir('informacion_producto')),
            const SizedBox(height: TamanosApp.paddingMedium),
            _construirFilaInfo(
              Icons.qr_code,
              proveedorIdioma.traducir('codigo'),
              producto.codigoParaMostrar,
            ),
            if (producto.codigoBarras != null)
              _construirFilaInfo(
                Icons.barcode_reader,
                proveedorIdioma.traducir('codigo_barras'),
                producto.codigoBarras!,
              ),
            if (producto.nombreCategoria != null)
              _construirFilaInfo(
                Icons.category,
                proveedorIdioma.traducir('categoria'),
                producto.nombreCategoria!,
              ),
            _construirFilaInfo(
              Icons.attach_money,
              proveedorIdioma.traducir('precio_venta'),
              formatoMoneda.format(producto.precioVenta),
              colorValor: ColoresApp.exitoso,
            ),
            if (producto.precioCosto != null && producto.precioCosto! > 0)
              _construirFilaInfo(
                Icons.shopping_cart,
                proveedorIdioma.traducir('precio_compra'),
                formatoMoneda.format(producto.precioCosto!),
              ),
            if (producto.descripcion != null &&
                producto.descripcion!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: TamanosApp.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      proveedorIdioma.traducir('descripcion'),
                      style: const TextStyle(
                        fontSize: TamanosApp.textoMedium,
                        fontWeight: FontWeight.bold,
                        color: ColoresApp.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: TamanosApp.paddingExtraSmall),
                    Text(
                      producto.descripcion!,
                      style: const TextStyle(
                        fontSize: TamanosApp.textoMedium,
                        color: ColoresApp.textoPrincipal,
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

  Widget _construirSeccionStock() {
    final estadoStock = _obtenerEstadoStock();

    return Card(
      color: estadoStock.colorTarjeta,
      child: Padding(
        padding: const EdgeInsets.all(TamanosApp.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  estadoStock.iconoStock,
                  color: estadoStock.colorIcono,
                  size: TamanosApp.iconoLarge,
                ),
                const SizedBox(width: TamanosApp.paddingMedium),
                Expanded(
                  child: Text(
                    proveedorIdioma.traducir('informacion_stock'),
                    style: const TextStyle(
                      fontSize: TamanosApp.textoLarge,
                      fontWeight: FontWeight.bold,
                      color: ColoresApp.textoPrincipal,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: TamanosApp.paddingMedium),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _construirItemStock(
                  proveedorIdioma.traducir('stock_actual'),
                  '${producto.stockActualSeguro}',
                  producto.unidadMedidaParaMostrar,
                  estadoStock.colorStock,
                ),
                _construirItemStock(
                  proveedorIdioma.traducir('stock_minimo'),
                  '${producto.stockMinimoSeguro}',
                  producto.unidadMedidaParaMostrar,
                  ColoresApp.textoSecundario,
                ),
              ],
            ),
            if (producto.tieneStockBajo) ...[
              const SizedBox(height: TamanosApp.paddingMedium),
              Container(
                padding: const EdgeInsets.all(TamanosApp.paddingMedium),
                decoration: BoxDecoration(
                  color: ColoresApp.advertencia.withOpacity(0.1),
                  borderRadius:
                      BorderRadius.circular(TamanosApp.radioContenedor),
                  border: Border.all(color: ColoresApp.advertencia),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning,
                      color: ColoresApp.advertencia,
                      size: TamanosApp.iconoMedium,
                    ),
                    const SizedBox(width: TamanosApp.paddingSmall),
                    Expanded(
                      child: Text(
                        proveedorIdioma.traducir('advertencia_stock_bajo'),
                        style: const TextStyle(
                          fontSize: TamanosApp.textoMedium,
                          color: ColoresApp.advertencia,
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

  Widget _construirSeccionLotes(BuildContext context) {
    return FutureBuilder(
      future: context
          .read<ProveedorProductos>()
          .obtenerLotesParaProducto(producto.id!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(TamanosApp.paddingLarge),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        final lotes = snapshot.data ?? [];

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(TamanosApp.paddingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _construirTituloSeccion(proveedorIdioma.traducir('lotes')),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/agregar-lote', extra: producto);
                      },
                      icon: const Icon(Icons.add, size: TamanosApp.iconoSmall),
                      label: Text(proveedorIdioma.traducir('agregar')),
                    ),
                  ],
                ),
                if (lotes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: TamanosApp.paddingLarge),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: TamanosApp.iconoExtraLarge,
                            color: ColoresApp.textoTerciario.withOpacity(0.5),
                          ),
                          const SizedBox(height: TamanosApp.paddingMedium),
                          Text(
                            proveedorIdioma.traducir('sin_lotes'),
                            style: const TextStyle(
                              fontSize: TamanosApp.textoMedium,
                              color: ColoresApp.textoTerciario,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...lotes.map((lote) => _construirItemLote(lote)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _construirItemLote(dynamic lote) {
    final formatoFecha = DateFormat('dd/MM/yyyy');

    return Container(
      margin: const EdgeInsets.only(top: TamanosApp.paddingMedium),
      padding: const EdgeInsets.all(TamanosApp.paddingMedium),
      decoration: BoxDecoration(
        color: ColoresApp.superficie,
        borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
        border: Border.all(color: ColoresApp.divisor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                lote.numeroLote ?? lote.codigoLoteInterno,
                style: const TextStyle(
                  fontSize: TamanosApp.textoMedium,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: TamanosApp.paddingSmall,
                  vertical: TamanosApp.paddingExtraSmall,
                ),
                decoration: BoxDecoration(
                  color: lote.cantidadActual > 0
                      ? ColoresApp.exitoso.withOpacity(0.1)
                      : ColoresApp.error.withOpacity(0.1),
                  borderRadius:
                      BorderRadius.circular(TamanosApp.radioContenedor),
                ),
                child: Text(
                  '${lote.cantidadActual} ${producto.unidadMedidaParaMostrar}',
                  style: TextStyle(
                    fontSize: TamanosApp.textoSmall,
                    color: lote.cantidadActual > 0
                        ? ColoresApp.exitoso
                        : ColoresApp.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (lote.fechaVencimiento != null) ...[
            const SizedBox(height: TamanosApp.paddingSmall),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: TamanosApp.iconoSmall,
                  color: lote.estaVencido
                      ? ColoresApp.error
                      : lote.proximoAVencer
                          ? ColoresApp.advertencia
                          : ColoresApp.textoTerciario,
                ),
                const SizedBox(width: TamanosApp.paddingExtraSmall),
                Text(
                  '${proveedorIdioma.traducir('vence')}: ${formatoFecha.format(lote.fechaVencimiento)}',
                  style: TextStyle(
                    fontSize: TamanosApp.textoSmall,
                    color: lote.estaVencido
                        ? ColoresApp.error
                        : lote.proximoAVencer
                            ? ColoresApp.advertencia
                            : ColoresApp.textoSecundario,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _construirBotonesAccion(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              context.push('/editar-producto', extra: producto);
            },
            icon: const Icon(Icons.edit),
            label: Text(proveedorIdioma.traducir('editar')),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                  vertical: TamanosApp.paddingMedium),
            ),
          ),
        ),
        const SizedBox(width: TamanosApp.paddingMedium),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              context.push('/agregar-lote', extra: producto);
            },
            icon: const Icon(Icons.add_box),
            label: Text(proveedorIdioma.traducir('agregar_stock')),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColoresApp.exitoso,
              padding: const EdgeInsets.symmetric(
                  vertical: TamanosApp.paddingMedium),
            ),
          ),
        ),
      ],
    );
  }

  Widget _construirTituloSeccion(String titulo) {
    return Text(
      titulo,
      style: const TextStyle(
        fontSize: TamanosApp.textoLarge,
        fontWeight: FontWeight.bold,
        color: ColoresApp.textoPrincipal,
      ),
    );
  }

  Widget _construirFilaInfo(IconData icono, String etiqueta, String valor,
      {Color? colorValor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TamanosApp.paddingSmall),
      child: Row(
        children: [
          Icon(icono,
              size: TamanosApp.iconoMedium, color: ColoresApp.textoTerciario),
          const SizedBox(width: TamanosApp.paddingMedium),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  etiqueta,
                  style: const TextStyle(
                    fontSize: TamanosApp.textoMedium,
                    color: ColoresApp.textoSecundario,
                  ),
                ),
                Flexible(
                  child: Text(
                    valor,
                    style: TextStyle(
                      fontSize: TamanosApp.textoMedium,
                      color: colorValor ?? ColoresApp.textoPrincipal,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirItemStock(
      String etiqueta, String valor, String unidad, Color color) {
    return Column(
      children: [
        Text(
          etiqueta,
          style: const TextStyle(
            fontSize: TamanosApp.textoSmall,
            color: ColoresApp.textoSecundario,
          ),
        ),
        const SizedBox(height: TamanosApp.paddingExtraSmall),
        Text(
          valor,
          style: TextStyle(
            fontSize: TamanosApp.textoExtraLarge,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          unidad,
          style: TextStyle(
            fontSize: TamanosApp.textoSmall,
            color: color.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  _EstadoStock _obtenerEstadoStock() {
    if (producto.stockActualSeguro == 0) {
      return _EstadoStock(
        colorFondo: ColoresApp.error,
        colorIcono: ColoresApp.error,
        textoEstado: proveedorIdioma.traducir('sin_stock'),
        iconoStock: Icons.remove_circle,
        colorStock: ColoresApp.error,
        colorTarjeta: ColoresApp.error.withOpacity(0.05),
      );
    } else if (producto.tieneStockBajo) {
      return _EstadoStock(
        colorFondo: ColoresApp.advertencia,
        colorIcono: ColoresApp.advertencia,
        textoEstado: proveedorIdioma.traducir('stock_bajo'),
        iconoStock: Icons.warning,
        colorStock: ColoresApp.advertencia,
        colorTarjeta: ColoresApp.advertencia.withOpacity(0.05),
      );
    } else {
      return _EstadoStock(
        colorFondo: ColoresApp.exitoso,
        colorIcono: ColoresApp.exitoso,
        textoEstado: proveedorIdioma.traducir('stock_ok'),
        iconoStock: Icons.check_circle,
        colorStock: ColoresApp.exitoso,
        colorTarjeta: ColoresApp.exitoso.withOpacity(0.05),
      );
    }
  }
}

class _EstadoStock {
  final Color colorFondo;
  final Color colorIcono;
  final String textoEstado;
  final IconData iconoStock;
  final Color colorStock;
  final Color colorTarjeta;

  _EstadoStock({
    required this.colorFondo,
    required this.colorIcono,
    required this.textoEstado,
    required this.iconoStock,
    required this.colorStock,
    required this.colorTarjeta,
  });
}
