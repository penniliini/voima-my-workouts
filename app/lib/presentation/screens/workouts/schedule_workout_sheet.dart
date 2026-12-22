// Modal sheet for scheduling a planned workout on a chosen date
// using one of the user's saved workout templates.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/workout_template.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/state/workout_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/location_input.dart';

class ScheduleWorkoutSheet extends StatefulWidget {
  const ScheduleWorkoutSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const ScheduleWorkoutSheet(),
    );
  }

  @override
  State<ScheduleWorkoutSheet> createState() => _ScheduleWorkoutSheetState();
}

class _ScheduleWorkoutSheetState extends State<ScheduleWorkoutSheet> {
  WorkoutTemplate? _selectedTemplate;
  DateTime _plannedDate = DateTime.now();
  final _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final templates = context.read<WorkoutProvider>().templates;
    if (templates.isNotEmpty) {
      _selectedTemplate = templates.first;
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _plannedDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) {
      setState(() => _plannedDate = picked);
    }
  }

  Future<void> _submit() async {
    final template = _selectedTemplate;
    if (template == null) return;
    await context.read<WorkoutProvider>().scheduleWorkout(
          template: template,
          plannedFor: _plannedDate,
          location: _locationController.text,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final provider = context.watch<WorkoutProvider>();
    final templates = provider.templates;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.scheduleWorkout, style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          if (templates.isEmpty)
            Text(
              l10n.noTemplatesAvailable,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            DropdownButtonFormField<int>(
              initialValue: _selectedTemplate?.id,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.selectProgramLabel,
              ),
              items: templates
                  .map(
                    (t) => DropdownMenuItem<int>(
                      value: t.id,
                      child: Text(t.name),
                    ),
                  )
                  .toList(),
              onChanged: (id) {
                setState(() {
                  _selectedTemplate =
                      templates.where((t) => t.id == id).firstOrNull;
                });
              },
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: _pickDate,
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.plannedDateLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          WorkoutFormatters.formatDate(_plannedDate),
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.edit_calendar_outlined),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LocationInputField(
              controller: _locationController,
              suggestions: provider.locations,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            AppButton(
              label: l10n.save,
              onPressed: _submit,
            ),
          ],
        ],
      ),
    );
  }
}
