import 'package:flutter/foundation.dart' show ChangeNotifier;
import '../models/notification_model.dart';
import '../models/report_model.dart';
import '../services/report_repository.dart';

class ReportStore extends ChangeNotifier {
  ReportStore(this.repository);
  final ReportRepository repository;
  List<ReportModel> _reports = [];
  List<CampusNotice> _notices = [];
  List<CatalogItem> categories = [], priorities = [], statuses = [];
  List<CampusLocation> locations = [];
  List<ReportEvent> _events = [];
  bool loading = false, busy = false, loaded = false, _disposed = false;
  String? error;
  Future<void>? _pendingLoad;
  List<ReportModel> get reports => List.unmodifiable(_reports);
  List<CampusNotice> get notices => List.unmodifiable(_notices);
  int count(ReportStatus status) =>
      _reports.where((r) => r.status == status).length;
  int get unread => _notices.where((n) => !n.read).length;
  ReportModel find(String id) => _reports.firstWhere((r) => r.id == id);
  List<ReportEvent> eventsFor(int id) =>
      _events.where((e) => e.reportId == id).toList();
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() =>
      _pendingLoad ??= _load().whenComplete(() => _pendingLoad = null);

  Future<void> _load() async {
    loading = true;
    error = null;
    _notify();
    try {
      final data = await repository.load();
      if (_disposed) return;
      _reports = data.reports;
      _notices = data.notices;
      _events = data.events;
      categories = data.categories;
      priorities = data.priorities;
      statuses = data.statuses;
      locations = data.locations;
      loaded = true;
    } catch (_) {
      error =
          'No pudimos actualizar los datos. Revisa tu conexión e inténtalo de nuevo.';
    } finally {
      loading = false;
      _notify();
    }
  }

  Future<T> _write<T>(Future<T> Function() action) async {
    if (busy) throw StateError('Hay una operación en curso.');
    busy = true;
    _notify();
    try {
      await _pendingLoad;
      return await action();
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<ReportModel> add({
    required String title,
    required Category category,
    required CampusLocation location,
    String? locationDetail,
    required String description,
    required Priority priority,
  }) => _write(() async {
    final report = await repository.create(
      title: title,
      description: description,
      categoryCode: category.code,
      priorityCode: priority.code,
      locationId: location.id,
      locationDetail: location.requiresDetail ? locationDetail : null,
    );
    if (!_disposed) _reports = [report, ..._reports];
    await load();
    return report;
  });
  Future<void> changeStatus(String id, ReportStatus status) => _write(() async {
    final updated = await repository.changeStatus(
      find(id).databaseId,
      status.code,
    );
    if (!_disposed) {
      _reports = [
        for (final r in _reports)
          if (r.id == id) updated else r,
      ];
    }
    await load();
  });
  Future<ReportModel> update(
    ReportModel original, {
    required String title,
    required Category category,
    required CampusLocation location,
    String? locationDetail,
    required String description,
    required Priority priority,
  }) => _write(() async {
    final updated = await repository.update(
      original.databaseId,
      title: title,
      description: description,
      categoryCode: category.code,
      priorityCode: priority.code,
      locationId: location.id,
      locationDetail: location.requiresDetail ? locationDetail : null,
    );
    if (!_disposed) {
      _reports = [
        for (final r in _reports)
          if (r.databaseId == updated.databaseId) updated else r,
      ];
    }
    await load();
    return updated;
  });
  Future<void> delete(ReportModel report) => _write(() async {
    await repository.delete(report.databaseId);
    if (!_disposed) {
      _reports.removeWhere((r) => r.databaseId == report.databaseId);
      _events.removeWhere((e) => e.reportId == report.databaseId);
      _notices.removeWhere((n) => n.report.databaseId == report.databaseId);
    }
    await load();
  });
  Future<void> markRead(CampusNotice notice) => _write(() async {
    await repository.markRead(notice.id);
    notice.read = true;
    _notify();
  });
  Future<void> markAllRead() => _write(() async {
    await repository.markRead(null);
    for (final notice in _notices) {
      notice.read = true;
    }
    _notify();
  });
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
