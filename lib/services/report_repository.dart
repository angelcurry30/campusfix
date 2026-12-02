import '../models/notification_model.dart';
import '../models/report_model.dart';

class CampusSnapshot {
  const CampusSnapshot({
    required this.categories,
    required this.priorities,
    required this.statuses,
    required this.locations,
    required this.reports,
    required this.notices,
    required this.events,
  });
  final List<CatalogItem> categories, priorities, statuses;
  final List<CampusLocation> locations;
  final List<ReportModel> reports;
  final List<CampusNotice> notices;
  final List<ReportEvent> events;
}

abstract interface class ReportRepository {
  Future<CampusSnapshot> load();
  Future<ReportModel> create({
    required String title,
    required String description,
    required String categoryCode,
    required String priorityCode,
    required int locationId,
    String? locationDetail,
  });
  Future<ReportModel> changeStatus(int id, String statusCode);
  Future<ReportModel> update(
    int id, {
    required String title,
    required String description,
    required String categoryCode,
    required String priorityCode,
    required int locationId,
    String? locationDetail,
  });
  Future<void> delete(int id);
  Future<void> markRead(int? noticeId);
  Future<String> evidenceUrl(ReportEvidence evidence);
}
