import 'package:flutter/widgets.dart';
import 'report_repository.dart';

class RepositoryScope extends InheritedWidget {
  const RepositoryScope({
    super.key,
    required this.repository,
    required super.child,
  });
  final ReportRepository repository;
  static ReportRepository read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RepositoryScope>()!.repository;
  @override
  bool updateShouldNotify(RepositoryScope oldWidget) =>
      repository != oldWidget.repository;
}
