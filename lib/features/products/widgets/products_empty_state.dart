// lib/features/products/widgets/estado_vacio_productos.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/providers/proveedor_idioma.dart';
import '../../../core/extensions/extensiones_contexto_build.dart';

class EstadoVacioProductos extends StatelessWidget {
  final bool tieneFiltros;
  final VoidCallback alLimpiarFiltros;
  final VoidCallback alAgregarProducto;

  const EstadoVacioProductos({
    super.key,
    required this.tieneFiltros,
    required this.alLimpiarFiltros,
    required this.alAgregarProducto,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorIdioma>(
      builder: (context, proveedorIdioma, child) {
        return Container(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: ColoresApp.principal.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  tieneFiltros ? Icons.search_off : Icons.inventory_2_outlined,
                  size: 60,
                  color: ColoresApp.principal.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                tieneFiltros
                    ? proveedorIdioma.traducir('no_products_found')
                    : proveedorIdioma.traducir('no_products_registered'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                tieneFiltros
                    ? proveedorIdioma.traducir('try_refresh')
                    : proveedorIdioma.traducir('start_managing_inventory'),
                style: const TextStyle(
                  fontSize: 16,
                  color: ColoresApp.textoSecundario,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              if (tieneFiltros)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: alLimpiarFiltros,
                    icon: const Icon(Icons.clear_all, size: 24),
                    label: Text(
                      proveedorIdioma.traducir('clear_filters'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: ColoresApp.principal,
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: alAgregarProducto,
                    icon: const Icon(Icons.add_circle, size: 24),
                    label: Text(
                      proveedorIdioma.traducir('add_first_product'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColoresApp.principal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
