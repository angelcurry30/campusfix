import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../providers/report_store.dart';
import '../services/data_error_message.dart';
import '../theme/app_theme.dart';
import '../widgets/screen_content.dart';

class NewReportScreen extends StatefulWidget {
  const NewReportScreen({super.key, required this.store, this.report});
  final ReportStore store;
  final ReportModel? report;

  @override
  State<NewReportScreen> createState() => _NewReportScreenState();
}

class _NewReportScreenState extends State<NewReportScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _other = TextEditingController();
  Category? _category;
  CampusLocation? _location;
  Priority? _priority;
  bool _saving = false;
  bool _submitted = false;
  bool get _editing => widget.report != null;

  @override
  void initState() {
    super.initState();
    final report = widget.report;
    if (report != null) {
      _title.text = report.title;
      _description.text = report.description;
      _other.text = report.locationDetail ?? '';
      _category = report.category;
      _priority = report.priority;
      _location = widget.store.locations
          .where((l) => l.id == report.locationId)
          .firstOrNull;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _other.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value?.trim().isEmpty ?? true) ? 'Completa este campo' : null;

  Future<void> _submit() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final invalid = _form.currentState!.validateGranularly();
    setState(() => _submitted = true);
    if (invalid.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && invalid.first.mounted) {
          Scrollable.ensureVisible(
            invalid.first.context,
            alignment: 0.2,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
          );
        }
      });
      return;
    }
    setState(() => _saving = true);
    try {
      final report = _editing
          ? await widget.store.update(
              widget.report!,
              title: _title.text.trim(),
              category: _category!,
              location: _location!,
              locationDetail: _location!.requiresDetail
                  ? _other.text.trim()
                  : null,
              description: _description.text.trim(),
              priority: _priority!,
            )
          : await widget.store.add(
              title: _title.text.trim(),
              category: _category!,
              location: _location!,
              locationDetail: _location!.requiresDetail
                  ? _other.text.trim()
                  : null,
              description: _description.text.trim(),
              priority: _priority!,
            );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editing
                ? 'Cambios de ${report.id} guardados'
                : 'Reporte ${report.id} enviado',
          ),
        ),
      );
      Navigator.of(context).pop(report);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              dataErrorMessage(
                error,
                'No se pudo guardar el reporte. Conservamos tus datos para que lo intentes de nuevo.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  DropdownButtonFormField<T> _dropdown<T>(
    String label,
    List<T> options,
    String Function(T) display,
    ValueChanged<T?> onChange, {
    T? initialValue,
  }) => DropdownButtonFormField<T>(
    initialValue: initialValue,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final option in options)
        DropdownMenuItem<T>(value: option, child: Text(display(option))),
    ],
    onChanged: _saving ? null : onChange,
    validator: (value) => value == null ? 'Selecciona una opción' : null,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_editing ? 'Editar reporte' : 'Nuevo reporte')),
    body: ScreenContent(
      child: AbsorbPointer(
        absorbing: _saving,
        child: SingleChildScrollView(
          padding: ScreenContent.padding,
          child: Form(
            key: _form,
            autovalidateMode: _submitted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _editing ? 'Actualizar incidencia' : '¿Qué ocurrió?',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Completa los campos para facilitar la atención de la incidencia.',
                  style: TextStyle(color: AppTheme.muted),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _title,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Título del reporte',
                    hintText: 'Lámpara fundida en salón B-204',
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                _dropdown(
                  'Categoría',
                  widget.store.categories,
                  (value) => value.label,
                  (value) => _category = value,
                  initialValue: _category,
                ),
                const SizedBox(height: 14),
                _dropdown(
                  'Ubicación',
                  widget.store.locations,
                  (value) => value.name,
                  (value) => setState(() => _location = value),
                  initialValue: _location,
                ),
                if (_location?.requiresDetail ?? false) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _other,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Especifica la ubicación',
                    ),
                    validator: _required,
                  ),
                ],
                const SizedBox(height: 14),
                TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 600,
                  decoration: const InputDecoration(
                    labelText: 'Descripción del problema',
                    alignLabelWithHint: true,
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                _dropdown(
                  'Prioridad',
                  widget.store.priorities,
                  (value) => value.label,
                  (value) => _priority = value,
                  initialValue: _priority,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: const Icon(Icons.send_outlined),
                  label: Text(
                    _saving
                        ? 'Guardando…'
                        : (_editing ? 'Guardar cambios' : 'Enviar reporte'),
                  ),
                ),
                if (_saving)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
