import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class QuickActionCard extends StatelessWidget {
  const QuickActionCard({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      leading: Icon(icon, color: AppTheme.navy),
      title: Text(label, style: Theme.of(context).textTheme.titleMedium),
      onTap: onTap,
    ),
  );
}
