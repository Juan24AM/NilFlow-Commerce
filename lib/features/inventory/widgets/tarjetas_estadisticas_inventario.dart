// lib/features/inventory/widgets/tarjetas_estadisticas_inventario.dart
import 'package:flutter/material.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/providers/proveedor_idioma.dart';

class TarjetasEstadisticasInventario extends StatelessWidget {
  final Map<String, dynamic> estadisticas;
  final ProveedorIdioma proveedorIdioma;
  final Function(String)? alTocarTarjeta;

  const TarjetasEstadisticasInventario({
    super.key,
    required this.estadisticas,
    required this.proveedorIdioma,
    this.alTocarTarjeta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Icon(Icons.analytics, color: ColoresApp.principal, size: 18),
              SizedBox(width: 4),
              Text(
                'Resumen',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 166,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _TarjetaEstadisticaCompacta(
                          titulo: proveedorIdioma.traducir('products'),
                          valor: estadisticas['totalProductos'].toString(),
                          icono: Icons.inventory_2,
                          color: ColoresApp.informacion,
                          esBueno: true,
                          alTocar: alTocarTarjeta != null
                              ? () => alTocarTarjeta!('productos')
                              : null,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _TarjetaEstadisticaCompacta(
                          titulo: proveedorIdioma.traducir('low_stock'),
                          valor: estadisticas['productosStockBajo'].toString(),
                          icono: Icons.warning,
                          color: ColoresApp.advertencia,
                          esBueno: estadisticas['productosStockBajo'] == 0,
                          alTocar: alTocarTarjeta != null
                              ? () => alTocarTarjeta!('stock_bajo')
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _TarjetaEstadisticaCompacta(
                          titulo: 'Vencidos',
                          valor: estadisticas['lotesVencidos'].toString(),
                          icono: Icons.dangerous,
                          color: ColoresApp.error,
                          esBueno: estadisticas['lotesVencidos'] == 0,
                          alTocar: alTocarTarjeta != null
                              ? () => alTocarTarjeta!('vencidos')
                              : null,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _TarjetaEstadisticaCompacta(
                          titulo: 'Por Vencer',
                          valor: estadisticas['lotesProximosVencer'].toString(),
                          icono: Icons.schedule,
                          color: ColoresApp.acento,
                          esBueno: estadisticas['lotesProximosVencer'] == 0,
                          alTocar: alTocarTarjeta != null
                              ? () => alTocarTarjeta!('por_vencer')
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaEstadisticaCompacta extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;
  final Color color;
  final bool esBueno;
  final VoidCallback? alTocar;

  const _TarjetaEstadisticaCompacta({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
    required this.esBueno,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icono, size: 18, color: color),
                  if (alTocar != null)
                    const Icon(Icons.arrow_forward_ios,
                        size: 10, color: ColoresApp.textoTerciario),
                ],
              ),
              Flexible(
                child: Center(
                  child: Text(
                    valor,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: esBueno ? ColoresApp.exitoso : color,
                    ),
                  ),
                ),
              ),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: ColoresApp.textoSecundario,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
