// lib/features/products/widgets/tarjeta_producto.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/producto.dart';
import '../models/extensiones_producto.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/providers/proveedor_moneda.dart';
import '../../../core/providers/proveedor_idioma.dart';
import '../../../core/extensions/extensiones_contexto_build.dart';

class TarjetaProducto extends StatelessWidget {
  final Producto producto;
  final VoidCallback alTocar;
  final VoidCallback? alEditar;
  final VoidCallback? alAgregarStock;

  const TarjetaProducto({
    super.key,
    required this.producto,
    required this.alTocar,
    this.alEditar,
    this.alAgregarStock,
  });

  @override
  Widget build(BuildContext context) {
    final tieneStockBajo = producto.tieneStockBajo;
    final sinStock = producto.sinStock;

    return Consumer2<ProveedorMoneda, ProveedorIdioma>(
      builder: (context, proveedorMoneda, proveedorIdioma, child) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: sinStock
                ? const BorderSide(color: ColoresApp.error, width: 1)
                : tieneStockBajo
                    ? const BorderSide(color: ColoresApp.advertencia, width: 1)
                    : BorderSide.none,
          ),
          child: InkWell(
            onTap: alTocar,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: sinStock
                          ? ColoresApp.error.withOpacity(0.1)
                          : tieneStockBajo
                              ? ColoresApp.advertencia.withOpacity(0.1)
                              : ColoresApp.exitoso.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.inventory_2,
                      size: 24,
                      color: sinStock
                          ? ColoresApp.error
                          : tieneStockBajo
                              ? ColoresApp.advertencia
                              : ColoresApp.exitoso,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          producto.nombre,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColoresApp.textoPrincipal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${proveedorIdioma.traducir('codigo')}: ${producto.codigoParaMostrar}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: ColoresApp.textoSecundario,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '${proveedorIdioma.traducir('stock')}: ${producto.stockActualSeguro} ${producto.unidadMedidaParaMostrar}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: sinStock
                                    ? ColoresApp.error
                                    : tieneStockBajo
                                        ? ColoresApp.advertencia
                                        : ColoresApp.exitoso,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              proveedorMoneda
                                  .formatearPrecioCorto(producto.precioVenta),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: ColoresApp.textoPrincipal,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (alEditar != null || alAgregarStock != null)
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (valor) {
                        switch (valor) {
                          case 'editar':
                            alEditar?.call();
                            break;
                          case 'agregar_stock':
                            alAgregarStock?.call();
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        if (alEditar != null)
                          PopupMenuItem(
                            value: 'editar',
                            child: Row(
                              children: [
                                const Icon(Icons.edit, size: 18),
                                const SizedBox(width: 8),
                                Text(proveedorIdioma.traducir('editar')),
                              ],
                            ),
                          ),
                        if (alAgregarStock != null)
                          PopupMenuItem(
                            value: 'agregar_stock',
                            child: Row(
                              children: [
                                const Icon(Icons.add_box, size: 18),
                                const SizedBox(width: 8),
                                Text(proveedorIdioma.traducir('agregar_stock')),
                              ],
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
