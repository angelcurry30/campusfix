import 'package:flutter/material.dart';

/// El contenido proviene de Supabase; solo iconos y colores son presentación.
class CatalogItem {
  const CatalogItem({
    required this.code,
    required this.label,
    this.description = '',
    this.order = 0,
  });
  factory CatalogItem.fromJson(Map<String, dynamic> json) => CatalogItem(
    code: json['codigo'] as String,
    label: json['nombre'] as String,
    description: json['descripcion'] as String? ?? '',
    order: json['orden'] as int? ?? 0,
  );
  final String code, label, description;
  final int order;
  Color get color => switch (code) {
    'resolved' => const Color(0xFF16723C),
    'review' || 'reopened' => const Color(0xFF6941A5),
    'progress' ||
    'waiting_materials' ||
    'waiting_information' => const Color(0xFF955000),
    'cancelled' || 'duplicate' => const Color(0xFF52647B),
    _ => const Color(0xFF24588F),
  };
  IconData get icon => switch (code) {
    'electricity' => Icons.lightbulb_outline,
    'plumbing' => Icons.water_drop_outlined,
    'infrastructure' => Icons.apartment,
    'cleaning' => Icons.cleaning_services_outlined,
    'technology' => Icons.wifi,
    'furniture' => Icons.chair_outlined,
    'security' => Icons.shield_outlined,
    'accessibility' => Icons.accessible,
    'gardening' => Icons.park_outlined,
    'received' => Icons.inbox_outlined,
    'review' => Icons.fact_check_outlined,
    'progress' => Icons.build_outlined,
    'resolved' => Icons.check_circle_outline,
    'scheduled' => Icons.event_outlined,
    'waiting_materials' || 'waiting_information' => Icons.hourglass_empty,
    'reopened' => Icons.restart_alt,
    'cancelled' => Icons.cancel_outlined,
    'duplicate' => Icons.copy_outlined,
    _ => Icons.assignment_outlined,
  };
  bool get isClosed =>
      const {'resolved', 'cancelled', 'duplicate'}.contains(code);
  @override
  bool operator ==(Object other) => other is CatalogItem && other.code == code;
  @override
  int get hashCode => code.hashCode;
}

typedef Category = CatalogItem;
typedef Priority = CatalogItem;
typedef ReportStatus = CatalogItem;

class CampusLocation {
  const CampusLocation({
    required this.id,
    required this.name,
    required this.requiresDetail,
  });
  factory CampusLocation.fromJson(Map<String, dynamic> json) => CampusLocation(
    id: json['id'] as int,
    name: json['nombre'] as String,
    requiresDetail: json['requiere_detalle'] as bool,
  );
  final int id;
  final String name;
  final bool requiresDetail;
  @override
  bool operator ==(Object other) => other is CampusLocation && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

class ReportEvidence {
  const ReportEvidence({
    required this.id,
    required this.bucket,
    required this.path,
    required this.name,
  });
  factory ReportEvidence.fromJson(Map<String, dynamic> json) => ReportEvidence(
    id: json['id'] as String,
    bucket: json['bucket'] as String,
    path: json['ruta_objeto'] as String,
    name: json['nombre_original'] as String,
  );
  final String id, bucket, path, name;
}

class ReportEvent {
  const ReportEvent({
    required this.id,
    required this.reportId,
    required this.status,
    required this.date,
  });
  final int id, reportId;
  final ReportStatus status;
  final DateTime date;
}

String formatDate(DateTime date) {
  const months = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];
  final local = date.toLocal();
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}

class ReportModel {
  const ReportModel({
    required this.databaseId,
    required this.title,
    required this.category,
    required this.location,
    required this.locationId,
    this.locationDetail,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.evidence = const [],
  });
  factory ReportModel.fromJson(Map<String, dynamic> json) {
    final location = json['ubicaciones'] as Map<String, dynamic>;
    return ReportModel(
      databaseId: json['id'] as int,
      title: json['titulo'] as String,
      description: json['descripcion'] as String,
      category: CatalogItem.fromJson(
        json['categorias'] as Map<String, dynamic>,
      ),
      priority: CatalogItem.fromJson(
        json['prioridades'] as Map<String, dynamic>,
      ),
      status: CatalogItem.fromJson(
        json['estados_reporte'] as Map<String, dynamic>,
      ),
      location:
          json['ubicacion_detalle'] as String? ?? location['nombre'] as String,
      locationId: json['ubicacion_id'] as int,
      locationDetail: json['ubicacion_detalle'] as String?,
      createdAt: DateTime.parse(json['creado_en'] as String),
      evidence: (json['evidencias'] as List<dynamic>? ?? [])
          .map((e) => ReportEvidence.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
  final int databaseId, locationId;
  final String title, location, description;
  final String? locationDetail;
  final Category category;
  final Priority priority;
  final ReportStatus status;
  final DateTime createdAt;
  final List<ReportEvidence> evidence;
  String get id => 'CF-${databaseId.toString().padLeft(3, '0')}';
  bool get hasPhoto => evidence.isNotEmpty;
  String get formattedDate => formatDate(createdAt);
  ReportModel withStatus(ReportStatus next) => ReportModel(
    databaseId: databaseId,
    title: title,
    category: category,
    location: location,
    locationId: locationId,
    locationDetail: locationDetail,
    description: description,
    priority: priority,
    status: next,
    createdAt: createdAt,
    evidence: evidence,
  );
}
