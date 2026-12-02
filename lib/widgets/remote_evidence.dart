import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../services/report_repository.dart';

class RemoteEvidence extends StatefulWidget {
  const RemoteEvidence({
    super.key,
    required this.evidence,
    required this.repository,
  });
  final ReportEvidence evidence;
  final ReportRepository repository;
  @override
  State<RemoteEvidence> createState() => _RemoteEvidenceState();
}

class _RemoteEvidenceState extends State<RemoteEvidence> {
  late Future<String> _url;
  @override
  void initState() {
    super.initState();
    _url = widget.repository.evidenceUrl(widget.evidence);
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(
            widget.evidence.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FutureBuilder<String>(
            future: _url,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox(
                  height: 160,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return Column(
                  children: [
                    const Text('No pudimos cargar la evidencia.'),
                    TextButton(
                      onPressed: () => setState(
                        () => _url = widget.repository.evidenceUrl(
                          widget.evidence,
                        ),
                      ),
                      child: const Text('Reintentar'),
                    ),
                  ],
                );
              }
              return Image.network(
                snapshot.data!,
                height: 200,
                fit: BoxFit.contain,
                semanticLabel: 'Evidencia adjunta: ${widget.evidence.name}',
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const SizedBox(
                        height: 200,
                        child: Center(
                          child: CircularProgressIndicator(
                            semanticsLabel: 'Cargando evidencia',
                          ),
                        ),
                      ),
                errorBuilder: (_, error, stack) => Column(
                  children: [
                    const Text('No se pudo mostrar la imagen.'),
                    TextButton(
                      onPressed: () => setState(
                        () => _url = widget.repository.evidenceUrl(
                          widget.evidence,
                        ),
                      ),
                      child: const Text('Reintentar imagen'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}
