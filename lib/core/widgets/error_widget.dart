// lib/core/widgets/widget_error.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colores_app.dart';
import '../constants/tamanos_app.dart';
import '../providers/proveedor_idioma.dart';

class WidgetErrorPersonalizado extends StatelessWidget {
  final String error;
  final VoidCallback? alReintentar;
  final IconData icono;
  final String? titulo;
  final String? textoReintentar;
  final bool mostrarDetalles;
  final Widget? accionPersonalizada;

  const WidgetErrorPersonalizado({
    super.key,
    required this.error,
    this.alReintentar,
    this.icono = Icons.error_outline,
    this.titulo,
    this.textoReintentar,
    this.mostrarDetalles = true,
    this.accionPersonalizada,
  });

  @override
  Widget build(BuildContext context) {
    final proveedorIdioma = context.watch<ProveedorIdioma>();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(TamanosApp.paddingExtraLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _construirIcono(),
            TamanosApp.espacioVerticalLarge,
            _construirTitulo(proveedorIdioma),
            if (mostrarDetalles) ...[
              TamanosApp.espacioVerticalMedium,
              _construirMensajeError(),
            ],
            TamanosApp.espacioVerticalExtraLarge,
            _construirAcciones(context, proveedorIdioma),
          ],
        ),
      ),
    );
  }

  Widget _construirIcono() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: TamanosApp.animacionLenta,
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            padding: const EdgeInsets.all(TamanosApp.paddingLarge),
            decoration: BoxDecoration(
              color: ColoresApp.error.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icono,
              size: TamanosApp.iconoExtraExtraLarge,
              color: ColoresApp.error.withOpacity(0.8),
            ),
          ),
        );
      },
    );
  }

  Widget _construirTitulo(ProveedorIdioma proveedorIdioma) {
    return Text(
      titulo ?? proveedorIdioma.traducir('ocurrio_error'),
      style: const TextStyle(
        fontSize: TamanosApp.textoExtraLarge,
        fontWeight: FontWeight.bold,
        color: ColoresApp.textoPrincipal,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _construirMensajeError() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.symmetric(
        horizontal: TamanosApp.paddingMedium,
        vertical: TamanosApp.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: ColoresApp.error.withOpacity(0.05),
        borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
        border: Border.all(
          color: ColoresApp.error.withOpacity(0.2),
        ),
      ),
      child: Text(
        _formatearMensajeError(error),
        style: const TextStyle(
          fontSize: TamanosApp.textoMedium,
          color: ColoresApp.textoSecundario,
        ),
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _construirAcciones(
      BuildContext context, ProveedorIdioma proveedorIdioma) {
    if (accionPersonalizada != null) {
      return accionPersonalizada!;
    }

    if (alReintentar == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: alReintentar,
          icon: const Icon(Icons.refresh),
          label: Text(
            textoReintentar ?? proveedorIdioma.traducir('reintentar'),
            style: const TextStyle(fontSize: TamanosApp.textoMedium),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: ColoresApp.principal,
            foregroundColor: ColoresApp.textoEnPrincipal,
            padding: const EdgeInsets.symmetric(
              horizontal: TamanosApp.paddingExtraLarge,
              vertical: TamanosApp.paddingMedium,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TamanosApp.radioBoton),
            ),
          ),
        ),
        TamanosApp.espacioVerticalMedium,
        TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(
            proveedorIdioma.traducir('atras'),
            style: const TextStyle(
              color: ColoresApp.textoSecundario,
              fontSize: TamanosApp.textoMedium,
            ),
          ),
        ),
      ],
    );
  }

  String _formatearMensajeError(String error) {
    if (error.contains('Exception:')) {
      return error.split('Exception:').last.trim();
    }
    if (error.contains('Error:')) {
      return error.split('Error:').last.trim();
    }

    final traduccionesError = {
      'Network error': 'Error de conexion a internet',
      'Connection timeout': 'Tiempo de conexion agotado',
      'Server error': 'Error del servidor',
      'Permission denied': 'Permiso denegado',
      'Not found': 'No encontrado',
      'Invalid data': 'Datos invalidos',
    };

    for (final entrada in traduccionesError.entries) {
      if (error.toLowerCase().contains(entrada.key.toLowerCase())) {
        return entrada.value;
      }
    }

    return error;
  }
}

class WidgetErrorRed extends StatelessWidget {
  final VoidCallback? alReintentar;

  const WidgetErrorRed({
    super.key,
    this.alReintentar,
  });

  @override
  Widget build(BuildContext context) {
    final proveedorIdioma = context.watch<ProveedorIdioma>();

    return WidgetErrorPersonalizado(
      error: proveedorIdioma.traducir('verificar_conexion_internet'),
      icono: Icons.wifi_off,
      titulo: proveedorIdioma.traducir('sin_conexion'),
      alReintentar: alReintentar,
      mostrarDetalles: false,
    );
  }
}

class WidgetErrorPermiso extends StatelessWidget {
  final String permiso;
  final VoidCallback? alSolicitarPermiso;

  const WidgetErrorPermiso({
    super.key,
    required this.permiso,
    this.alSolicitarPermiso,
  });

  @override
  Widget build(BuildContext context) {
    final proveedorIdioma = context.watch<ProveedorIdioma>();

    return WidgetErrorPersonalizado(
      error: proveedorIdioma.traducirConParametros(
          'permiso_requerido_para', {'permiso': permiso}),
      icono: Icons.lock_outline,
      titulo: proveedorIdioma.traducir('permiso_requerido'),
      accionPersonalizada: Column(
        children: [
          ElevatedButton.icon(
            onPressed: alSolicitarPermiso,
            icon: const Icon(Icons.settings),
            label: Text(proveedorIdioma.traducir('otorgar_permiso')),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColoresApp.principal,
              padding: const EdgeInsets.symmetric(
                horizontal: TamanosApp.paddingExtraLarge,
                vertical: TamanosApp.paddingMedium,
              ),
            ),
          ),
          TamanosApp.espacioVerticalMedium,
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(proveedorIdioma.traducir('tal_vez_despues')),
          ),
        ],
      ),
    );
  }
}

class WidgetErrorEnLinea extends StatelessWidget {
  final String error;
  final VoidCallback? alReintentar;
  final bool compacto;

  const WidgetErrorEnLinea({
    super.key,
    required this.error,
    this.alReintentar,
    this.compacto = false,
  });

  @override
  Widget build(BuildContext context) {
    final proveedorIdioma = context.watch<ProveedorIdioma>();

    if (compacto) {
      return Container(
        padding: const EdgeInsets.all(TamanosApp.paddingMedium),
        decoration: BoxDecoration(
          color: ColoresApp.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(TamanosApp.radioContenedor),
          border: Border.all(color: ColoresApp.error.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: ColoresApp.error,
              size: TamanosApp.iconoMedium,
            ),
            TamanosApp.espacioHorizontalSmall,
            Expanded(
              child: Text(
                error,
                style: const TextStyle(
                  color: ColoresApp.error,
                  fontSize: TamanosApp.textoSmall,
                ),
              ),
            ),
            if (alReintentar != null)
              IconButton(
                onPressed: alReintentar,
                icon: const Icon(Icons.refresh),
                color: ColoresApp.error,
                iconSize: TamanosApp.iconoMedium,
              ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(TamanosApp.paddingLarge),
      decoration: BoxDecoration(
        color: ColoresApp.error.withOpacity(0.05),
        borderRadius: BorderRadius.circular(TamanosApp.radioTarjeta),
        border: Border.all(color: ColoresApp.error.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(TamanosApp.paddingSmall),
                decoration: BoxDecoration(
                  color: ColoresApp.error.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  color: ColoresApp.error,
                  size: TamanosApp.iconoLarge,
                ),
              ),
              TamanosApp.espacioHorizontalMedium,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      proveedorIdioma.traducir('error'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ColoresApp.error,
                        fontSize: TamanosApp.textoMedium,
                      ),
                    ),
                    TamanosApp.espacioVerticalExtraSmall,
                    Text(
                      error,
                      style: TextStyle(
                        color: ColoresApp.error.withOpacity(0.8),
                        fontSize: TamanosApp.textoSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (alReintentar != null) ...[
            TamanosApp.espacioVerticalMedium,
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: alReintentar,
                icon: const Icon(Icons.refresh, size: TamanosApp.iconoSmall),
                label: Text(proveedorIdioma.traducir('intentar_nuevamente')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ColoresApp.error,
                  side: const BorderSide(color: ColoresApp.error),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class WidgetErrorVacio extends StatelessWidget {
  final String mensaje;
  final IconData icono;
  final Widget? accion;
  final String? textoAccion;
  final VoidCallback? alPresionarAccion;

  const WidgetErrorVacio({
    super.key,
    required this.mensaje,
    this.icono = Icons.inbox_outlined,
    this.accion,
    this.textoAccion,
    this.alPresionarAccion,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(TamanosApp.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(TamanosApp.paddingLarge),
              decoration: BoxDecoration(
                color: ColoresApp.textoSecundario.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icono,
                size: TamanosApp.iconoExtraLarge,
                color: ColoresApp.textoSecundario,
              ),
            ),
            TamanosApp.espacioVerticalLarge,
            Text(
              mensaje,
              style: const TextStyle(
                fontSize: TamanosApp.textoLarge,
                fontWeight: FontWeight.w500,
                color: ColoresApp.textoSecundario,
              ),
              textAlign: TextAlign.center,
            ),
            if (accion != null) ...[
              TamanosApp.espacioVerticalLarge,
              accion!,
            ] else if (alPresionarAccion != null && textoAccion != null) ...[
              TamanosApp.espacioVerticalLarge,
              ElevatedButton(
                onPressed: alPresionarAccion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColoresApp.principal,
                  foregroundColor: ColoresApp.textoEnPrincipal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: TamanosApp.paddingLarge,
                    vertical: TamanosApp.paddingMedium,
                  ),
                ),
                child: Text(textoAccion!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class WidgetCargandoConError extends StatelessWidget {
  final String textoError;
  final VoidCallback? alReintentar;
  final bool estaCargando;

  const WidgetCargandoConError({
    super.key,
    required this.textoError,
    this.alReintentar,
    this.estaCargando = false,
  });

  @override
  Widget build(BuildContext context) {
    if (estaCargando) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return WidgetErrorEnLinea(
      error: textoError,
      alReintentar: alReintentar,
      compacto: true,
    );
  }
}
