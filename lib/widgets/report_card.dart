import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.report, required this.onTap});
  final ReportModel report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFE6EFF9),
              foregroundColor: AppTheme.navy,
              child: Icon(report.category.icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${report.id}  ·  ${report.formattedDate}',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    report.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${report.category.label}  ·  ${report.location}',
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                  Wrap(
                    spacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusBadge(status: report.status),
                      Text(
                        'Prioridad ${report.priority.label.toLowerCase()}',
                        style: TextStyle(
                          color:
                              const {
                                'high',
                                'urgent',
                                'critical',
                              }.contains(report.priority.code)
                              ? const Color(0xFFB22222)
                              : AppTheme.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.muted),
          ],
        ),
      ),
    ),
  );
}
