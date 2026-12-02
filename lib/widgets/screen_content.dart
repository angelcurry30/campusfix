import 'package:flutter/material.dart';

class ScreenContent extends StatelessWidget {
  const ScreenContent({super.key, required this.child});
  final Widget child;
  static const padding = EdgeInsets.fromLTRB(20, 12, 20, 28);

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: SizedBox.expand(child: child),
      ),
    ),
  );
}

class CampusMark extends StatelessWidget {
  const CampusMark({super.key, this.size = 46});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: const Color(0xFFDCEBFC),
      borderRadius: BorderRadius.circular(size * .27),
    ),
    child: Icon(
      Icons.school_rounded,
      color: const Color(0xFF173F73),
      size: size * .55,
    ),
  );
}

class EvidencePreview extends StatelessWidget {
  const EvidencePreview({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: const Color(0xFFE6EFF9),
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Column(
      children: [
        Icon(Icons.image_outlined, size: 38, color: Color(0xFF173F73)),
        SizedBox(height: 6),
        Text('Vista previa de evidencia simulada', textAlign: TextAlign.center),
      ],
    ),
  );
}
