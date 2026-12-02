import 'report_model.dart';

class CampusNotice {
  CampusNotice({
    required this.id,
    required this.report,
    required this.date,
    this.read = false,
  });
  final int id;
  final ReportModel report;
  final DateTime date;
  bool read;
  String get title => switch (report.status.code) {
    'received' => 'Tu reporte fue recibido',
    'review' => 'Tu incidencia está en revisión',
    'progress' => 'Mantenimiento comenzó a trabajar',
    'resolved' => 'Tu incidencia fue resuelta',
    _ => 'Tu reporte cambió a ${report.status.label.toLowerCase()}',
  };
}
