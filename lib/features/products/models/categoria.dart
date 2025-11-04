// lib/features/products/models/categoria.dart
class Categoria {
  final int? id;
  final String nombre;
  final String? descripcion;
  final bool activo;
  final DateTime? fechaCreacion;

  Categoria({
    this.id,
    required this.nombre,
    this.descripcion,
    this.activo = true,
    this.fechaCreacion,
  });

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'activo': activo ? 1 : 0,
      'fecha_creacion': fechaCreacion?.toIso8601String(),
    };
  }

  factory Categoria.desdeMapa(Map<String, dynamic> mapa) {
    return Categoria(
      id: mapa['id'],
      nombre: mapa['nombre'] ?? '',
      descripcion: mapa['descripcion'],
      activo: mapa['activo'] == 1,
      fechaCreacion: mapa['fecha_creacion'] != null
          ? DateTime.parse(mapa['fecha_creacion'])
          : null,
    );
  }

  @override
  String toString() {
    return 'Categoria{id: $id, nombre: $nombre}';
  }
}
