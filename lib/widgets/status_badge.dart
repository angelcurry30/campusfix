import 'package:flutter/material.dart';

import '../models/report_model.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final ReportStatus status;

  @override
  Widget build(BuildContext context) => Chip(
    visualDensity: VisualDensity.compact,
    side: BorderSide.none,
    backgroundColor: status.color.withValues(alpha: .10),
    avatar: Icon(status.icon, size: 16, color: status.color),
    label: Text(
      status.label,
      style: TextStyle(color: status.color, fontWeight: FontWeight.w700),
    ),
  );
}
