// lib/features/dashboard/widgets/ventas_recientes.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/estadisticas_panel.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/constants/tamanos_app.dart';
import '../../../core/providers/proveedor_idioma.dart';

class WidgetVentasRecientes extends StatelessWidget {
  final List<VentaReciente> ventasRecientes;
  final ProveedorIdioma proveedorIdioma;

  const WidgetVentasRecientes({
    super.key,
    required this.ventasRecientes,
    required this.proveedorIdioma,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _construirEncabezado(context),
        const SizedBox(height: TamanosApp.paddingMedium),
        if (ventasRecientes.isEmpty)
          _construirEstadoVacio()
        else
          _construirListaVentas(),
      ],
    );
  }

  Widget _construirEncabezado(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          proveedorIdioma.traducir('ventas_recientes'),
          style: const TextStyle(
            fontSize: TamanosApp.textoExtraLarge,
            fontWeight: FontWeight.bold,
            color: ColoresApp.textoPrincipal,
          ),
        ),
        if (ventasRecientes.isNotEmpty)
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Próximamente: Historial de ventas'),
                ),
              );
            },
            child: Text(
              proveedorIdioma.traducir('ver_todo'),
              style: const TextStyle(
                fontSize: TamanosApp.textoMedium,
                color: ColoresApp.principal,
              ),
            ),
          ),
      ],
    );
  }

  Widget _construirEstadoVacio() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(TamanosApp.paddingLarge),
        child: Column(
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: TamanosApp.iconoExtraExtraLarge,
              color: ColoresApp.textoTerciario,
            ),
            const SizedBox(height: TamanosApp.paddingMedium),
            Text(
              proveedorIdioma.traducir('sin_ventas_registradas'),
              style: const TextStyle(
                fontSize: TamanosApp.textoLarge,
                fontWeight: FontWeight.w600,
                color: ColoresApp.textoSecundario,
              ),
            ),
            const SizedBox(height: TamanosApp.paddingSmall),
            Text(
              proveedorIdioma.traducir('ventas_apareceran_aqui'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: TamanosApp.textoMedium,
                color: ColoresApp.textoTerciario,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirListaVentas() {
    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: ventasRecientes.length,
        separatorBuilder: (context, index) => const Divider(
          height: 1,
          thickness: 1,
          color: ColoresApp.divisor,
        ),
        itemBuilder: (context, index) => _ElementoVenta(
          venta: ventasRecientes[index],
          proveedorIdioma: proveedorIdioma,
        ),
      ),
    );
  }
}

class _ElementoVenta extends StatelessWidget {
  final VentaReciente venta;
  final ProveedorIdioma proveedorIdioma;

  const _ElementoVenta({
    required this.venta,
    required this.proveedorIdioma,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(TamanosApp.paddingMedium),
      child: Row(
        children: [
          RepaintBoundary(
            child: Container(
              padding: const EdgeInsets.all(TamanosApp.paddingSmall),
              decoration: BoxDecoration(
                color: ColoresApp.exitoso.withOpacity(0.1),
                borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
              ),
              child: const Icon(
                Icons.point_of_sale,
                size: TamanosApp.iconoMedium,
                color: ColoresApp.exitoso,
              ),
            ),
          ),
          const SizedBox(width: TamanosApp.paddingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  venta.numeroVenta,
                  style: const TextStyle(
                    fontSize: TamanosApp.textoLarge,
                    fontWeight: FontWeight.w600,
                    color: ColoresApp.textoPrincipal,
                  ),
                ),
                const SizedBox(height: TamanosApp.paddingExtraSmall),
                Text(
                  _formatearFecha(venta.fechaVenta),
                  style: const TextStyle(
                    fontSize: TamanosApp.textoSmall,
                    color: ColoresApp.textoTerciario,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatearMoneda(venta.total),
                style: const TextStyle(
                  fontSize: TamanosApp.textoLarge,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.exitoso,
                ),
              ),
              const SizedBox(height: TamanosApp.paddingExtraSmall),
              if (venta.reciboEnviado)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TamanosApp.paddingSmall,
                    vertical: TamanosApp.paddingExtraSmall,
                  ),
                  decoration: BoxDecoration(
                    color: ColoresApp.informacion.withOpacity(0.1),
                    borderRadius:
                        BorderRadius.circular(TamanosApp.radioContenedor),
                  ),
                  child: Text(
                    proveedorIdioma.traducir('enviado'),
                    style: const TextStyle(
                      fontSize: TamanosApp.textoExtraSmall,
                      color: ColoresApp.informacion,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatearMoneda(double cantidad) {
    return NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
    ).format(cantidad);
  }

  String _formatearFecha(DateTime fecha) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha);

    if (diferencia.inDays == 0) {
      return '${proveedorIdioma.traducir('hoy')} ${DateFormat('HH:mm').format(fecha)}';
    } else if (diferencia.inDays == 1) {
      return '${proveedorIdioma.traducir('ayer')} ${DateFormat('HH:mm').format(fecha)}';
    } else if (diferencia.inDays < 7) {
      return '${diferencia.inDays} ${proveedorIdioma.traducir('dias')} ${DateFormat('HH:mm').format(fecha)}';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(fecha);
    }
  }
}
