// lib/features/dashboard/widgets/acciones_rapidas.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/constants/tamanos_app.dart';
import '../../../core/providers/proveedor_idioma.dart';

class WidgetAccionesRapidas extends StatelessWidget {
  final ProveedorIdioma proveedorIdioma;

  const WidgetAccionesRapidas({
    super.key,
    required this.proveedorIdioma,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          proveedorIdioma.traducir('acciones_rapidas'),
          style: const TextStyle(
            fontSize: TamanosApp.textoExtraLarge,
            fontWeight: FontWeight.bold,
            color: ColoresApp.textoPrincipal,
          ),
        ),
        const SizedBox(height: TamanosApp.paddingMedium),
        Row(
          children: [
            Expanded(
              child: _BotonAccionRapida(
                titulo: proveedorIdioma.traducir('nueva_venta'),
                icono: Icons.point_of_sale,
                color: ColoresApp.exitoso,
                alTocar: () => context.go('/pos'),
              ),
            ),
            const SizedBox(width: TamanosApp.paddingMedium),
            Expanded(
              child: _BotonAccionRapida(
                titulo: proveedorIdioma.traducir('agregar_producto'),
                icono: Icons.add_circle,
                color: ColoresApp.principal,
                alTocar: () => context.push('/agregar-producto'),
              ),
            ),
          ],
        ),
        const SizedBox(height: TamanosApp.paddingMedium),
        Row(
          children: [
            Expanded(
              child: _BotonAccionRapida(
                titulo: proveedorIdioma.traducir('inventario'),
                icono: Icons.inventory_2,
                color: ColoresApp.acento,
                alTocar: () => context.go('/inventario'),
              ),
            ),
            const SizedBox(width: TamanosApp.paddingMedium),
            Expanded(
              child: _BotonAccionRapida(
                titulo: proveedorIdioma.traducir('reportes'),
                icono: Icons.analytics,
                color: ColoresApp.informacion,
                alTocar: () => context.go('/reports'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BotonAccionRapida extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final Color color;
  final VoidCallback alTocar;

  const _BotonAccionRapida({
    required this.titulo,
    required this.icono,
    required this.color,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: TamanosApp.elevacionTarjeta,
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(TamanosApp.radioTarjeta),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 80,
          ),
          padding: const EdgeInsets.all(TamanosApp.paddingMedium),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(TamanosApp.paddingMedium),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius:
                      BorderRadius.circular(TamanosApp.radioContenedor),
                ),
                child: Icon(
                  icono,
                  size: TamanosApp.iconoExtraLarge,
                  color: color,
                ),
              ),
              const SizedBox(height: TamanosApp.paddingSmall),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: TamanosApp.textoLarge,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
