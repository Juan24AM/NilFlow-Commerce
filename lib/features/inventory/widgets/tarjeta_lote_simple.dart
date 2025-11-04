// lib/features/inventory/widgets/tarjeta_lote_simple.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../products/models/lote.dart';
import '../../products/models/extensiones_lote.dart';
import '../../../core/constants/colores_app.dart';

class TarjetaLoteSimple extends StatelessWidget {
  final Lote lote;
  final VoidCallback? alTocar;
  final VoidCallback? alAjustarStock;
  final VoidCallback? alMarcarVencido;
  final bool mostrarNombreProducto;
  final bool esCompacto;

  static final DateFormat _formatoFecha = DateFormat('dd/MM/yyyy');

  const TarjetaLoteSimple({
    super.key,
    required this.lote,
    this.alTocar,
    this.alAjustarStock,
    this.alMarcarVencido,
    this.mostrarNombreProducto = true,
    this.esCompacto = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorEstado = _obtenerColorEstado();
    final esUrgente = _esUrgente();

    return Card(
      margin: EdgeInsets.only(bottom: esCompacto ? 8 : 12),
      elevation: esUrgente ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: esUrgente
            ? BorderSide(color: colorEstado, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(esCompacto ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _construirFilaPrincipal(colorEstado),
              if (!esCompacto) ...[
                const SizedBox(height: 12),
                _construirInfoFecha(colorEstado),
                if (_tieneAcciones()) ...[
                  const SizedBox(height: 12),
                  _construirBotonesAccion(),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirFilaPrincipal(Color colorEstado) {
    return Row(
      children: [
        Container(
          width: esCompacto ? 40 : 48,
          height: esCompacto ? 40 : 48,
          decoration: BoxDecoration(
            color: colorEstado.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorEstado.withOpacity(0.3)),
          ),
          child: Icon(
            _obtenerIconoEstado(),
            size: esCompacto ? 20 : 24,
            color: colorEstado,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (mostrarNombreProducto && lote.nombreProducto != null) ...[
                Text(
                  lote.nombreProducto!,
                  style: TextStyle(
                    fontSize: esCompacto ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: ColoresApp.textoPrincipal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
              ],
              Text(
                'Lote: ${lote.numeroLote ?? lote.codigoLoteInterno ?? 'SIN-NUMERO'}',
                style: TextStyle(
                  fontSize: esCompacto ? 12 : 14,
                  color: ColoresApp.textoSecundario,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Text(
                    'Cantidad: ',
                    style: TextStyle(
                      fontSize: 14,
                      color: ColoresApp.textoSecundario,
                    ),
                  ),
                  Text(
                    '${lote.cantidadActual}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colorEstado,
                    ),
                  ),
                  if (lote.cantidadInicial != lote.cantidadActual)
                    Text(
                      ' de ${lote.cantidadInicial}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: ColoresApp.textoTerciario,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (_deberaMostrarInsignia()) _construirInsigniaEstado(colorEstado),
        if (alTocar != null)
          const Padding(
            padding: EdgeInsets.only(left: 8),
            child: Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: ColoresApp.textoTerciario,
            ),
          ),
      ],
    );
  }

  Widget _construirInfoFecha(Color colorEstado) {
    if (lote.fechaVencimiento == null) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ColoresApp.fondo,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline,
                size: 16, color: ColoresApp.textoTerciario),
            SizedBox(width: 8),
            Text(
              'Sin fecha de vencimiento',
              style: TextStyle(
                fontSize: 14,
                color: ColoresApp.textoTerciario,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colorEstado.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorEstado.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today,
            size: 16,
            color: colorEstado,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _obtenerTextoFecha(),
              style: TextStyle(
                fontSize: 14,
                color: colorEstado,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirBotonesAccion() {
    return Row(
      children: [
        if (alAjustarStock != null && lote.cantidadActual > 0)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: alAjustarStock,
              icon: const Icon(Icons.edit, size: 18),
              label: const Text(
                'Ajustar',
                style: TextStyle(fontSize: 14),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 8),
                side: const BorderSide(color: ColoresApp.principal),
              ),
            ),
          ),
        if (alAjustarStock != null && alMarcarVencido != null)
          const SizedBox(width: 8),
        if (alMarcarVencido != null && lote.cantidadActual > 0)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: alMarcarVencido,
              icon: const Icon(Icons.dangerous, size: 18),
              label: const Text(
                'Vencido',
                style: TextStyle(fontSize: 14),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColoresApp.error,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
      ],
    );
  }

  Widget _construirInsigniaEstado(Color colorEstado) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorEstado,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _obtenerTextoEstado(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _obtenerColorEstado() {
    if (lote.cantidadActual <= 0) return ColoresApp.error;
    if (lote.estaVencido) return ColoresApp.error;
    if (lote.proximoAVencer) return ColoresApp.advertencia;
    return ColoresApp.exitoso;
  }

  IconData _obtenerIconoEstado() {
    if (lote.cantidadActual <= 0) return Icons.remove_circle;
    if (lote.estaVencido) return Icons.dangerous;
    if (lote.proximoAVencer) return Icons.warning;
    return Icons.batch_prediction;
  }

  bool _esUrgente() {
    return lote.estaVencido || lote.proximoAVencer || lote.cantidadActual <= 0;
  }

  bool _deberaMostrarInsignia() {
    return lote.estaVencido || lote.proximoAVencer;
  }

  String _obtenerTextoEstado() {
    if (lote.estaVencido) return 'VENCIDO';
    if (lote.proximoAVencer) return 'POR VENCER';
    return 'OK';
  }

  String _obtenerTextoFecha() {
    if (lote.fechaVencimiento == null) {
      return 'Sin fecha de vencimiento';
    }

    if (lote.estaVencido) {
      return 'Vencido el ${_formatoFecha.format(lote.fechaVencimiento!)}';
    }

    if (lote.proximoAVencer) {
      final dias = lote.diasParaVencer;
      switch (dias) {
        case 0:
          return '¡Vence HOY!';
        case 1:
          return 'Vence MAÑANA';
        default:
          return 'Vence en $dias días';
      }
    }

    return 'Vence: ${_formatoFecha.format(lote.fechaVencimiento!)}';
  }

  bool _tieneAcciones() {
    return alAjustarStock != null || alMarcarVencido != null;
  }
}

class ElementoLoteCompacto extends StatelessWidget {
  final Lote lote;
  final VoidCallback? alTocar;

  const ElementoLoteCompacto({
    super.key,
    required this.lote,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return TarjetaLoteSimple(
      lote: lote,
      alTocar: alTocar,
      mostrarNombreProducto: false,
      esCompacto: true,
    );
  }
}

class TarjetaLoteDashboard extends StatelessWidget {
  final Lote lote;
  final VoidCallback? alTocar;

  const TarjetaLoteDashboard({
    super.key,
    required this.lote,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final colorEstado = lote.estaVencido
        ? ColoresApp.error
        : lote.proximoAVencer
            ? ColoresApp.advertencia
            : ColoresApp.exitoso;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colorEstado.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  lote.estaVencido
                      ? Icons.dangerous
                      : lote.proximoAVencer
                          ? Icons.warning
                          : Icons.batch_prediction,
                  size: 18,
                  color: colorEstado,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lote.nombreProducto ?? 'Producto',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: ColoresApp.textoPrincipal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Stock: ${lote.cantidadActual} - ${_obtenerTextoEstadoVencimiento()}',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorEstado,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (alTocar != null)
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: ColoresApp.textoTerciario,
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _obtenerTextoEstadoVencimiento() {
    if (lote.fechaVencimiento == null) {
      return 'Sin fecha de vencimiento';
    }

    if (lote.estaVencido) {
      return 'Vencido';
    }

    if (lote.proximoAVencer) {
      final dias = lote.diasParaVencer;
      if (dias == 0) return 'Vence hoy';
      if (dias == 1) return 'Vence mañana';
      return 'Vence en $dias días';
    }

    return 'Vigente';
  }
}

class ResumenLotesProducto extends StatelessWidget {
  final List<Lote> lotes;
  final VoidCallback? alVerTodos;
  final Function(Lote)? alTocarLote;

  const ResumenLotesProducto({
    super.key,
    required this.lotes,
    this.alVerTodos,
    this.alTocarLote,
  });

  @override
  Widget build(BuildContext context) {
    if (lotes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ColoresApp.fondo,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'No hay lotes registrados',
            style: TextStyle(
              fontSize: 14,
              color: ColoresApp.textoTerciario,
            ),
          ),
        ),
      );
    }

    final lotesActivos = lotes.where((l) => l.cantidadActual > 0).toList();
    final lotesUrgentes =
        lotesActivos.where((l) => l.estaVencido || l.proximoAVencer).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColoresApp.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${lotesActivos.length} ${lotesActivos.length == 1 ? 'Lote Activo' : 'Lotes Activos'}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColoresApp.textoPrincipal,
                    ),
                  ),
                  if (lotesUrgentes.isNotEmpty)
                    Text(
                      '${lotesUrgentes.length} necesitan atención',
                      style: const TextStyle(
                        fontSize: 12,
                        color: ColoresApp.advertencia,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              if (alVerTodos != null && lotesActivos.length > 3)
                TextButton(
                  onPressed: alVerTodos,
                  child: const Text(
                    'Ver todos',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...lotesActivos.take(3).map(
                (lote) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TarjetaLoteDashboard(
                    lote: lote,
                    alTocar:
                        alTocarLote != null ? () => alTocarLote!(lote) : null,
                  ),
                ),
              ),
          if (lotesActivos.length > 3)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ColoresApp.fondo,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Y ${lotesActivos.length - 3} lotes más...',
                style: const TextStyle(
                  fontSize: 12,
                  color: ColoresApp.textoSecundario,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}
