// lib/features/dashboard/widgets/tarjeta_estadisticas.dart
import 'package:flutter/material.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/constants/tamanos_app.dart';

class TarjetaEstadisticas extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;
  final Color color;
  final String? subtitulo;
  final VoidCallback? alTocar;

  const TarjetaEstadisticas({
    super.key,
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
    this.subtitulo,
    this.alTocar,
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
            minHeight: TamanosApp.alturaTarjetaEstadistica,
          ),
          padding: const EdgeInsets.all(TamanosApp.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    icono,
                    size: TamanosApp.iconoLarge,
                    color: color,
                  ),
                  RepaintBoundary(
                    child: Container(
                      padding:
                          const EdgeInsets.all(TamanosApp.paddingExtraSmall),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(TamanosApp.radioContenedor),
                      ),
                      child: Icon(
                        Icons.trending_up,
                        size: TamanosApp.iconoSmall,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: TamanosApp.paddingSmall),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: TamanosApp.textoExtraLarge,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: TamanosApp.paddingExtraSmall),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: TamanosApp.textoMedium,
                  color: ColoresApp.textoSecundario,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitulo != null) ...[
                const SizedBox(height: TamanosApp.paddingExtraSmall),
                Text(
                  subtitulo!,
                  style: TextStyle(
                    fontSize: TamanosApp.textoSmall,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
