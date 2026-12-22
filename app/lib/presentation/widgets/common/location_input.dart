// Reusable workout location text input with clickable suggestions from
// previously used locations, plus a dialog wrapper for quick editing.

import 'package:material_ui/material_ui.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';

class LocationInputField extends StatelessWidget {
  const LocationInputField({
    super.key,
    required this.controller,
    required this.suggestions,
    required this.onChanged,
  });

  final TextEditingController controller;
  final List<String> suggestions;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = controller.text.trim().toLowerCase();
    final filtered = suggestions
        .where(
          (loc) =>
              query.isEmpty ||
              (loc.toLowerCase().contains(query) &&
                  loc.toLowerCase() != query),
        )
        .take(8)
        .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextFormField(
          controller: controller,
          labelText: l10n.locationLabel,
          hintText: l10n.locationHint,
          prefixIcon: Icons.location_on_outlined,
          maxLength: WorkoutSession.maxLocationLength,
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                  icon: const Icon(Icons.close),
                )
              : null,
          onChanged: onChanged,
        ),
        if (filtered.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: filtered
                .map(
                  (loc) => ActionChip(
                    avatar: const Icon(Icons.location_on_outlined, size: 16),
                    label: Text(loc),
                    onPressed: () {
                      controller.text = loc;
                      controller.selection = TextSelection.collapsed(
                        offset: loc.length,
                      );
                      onChanged(loc);
                    },
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}

class LocationPickerDialog extends StatefulWidget {
  const LocationPickerDialog({
    super.key,
    required this.initialLocation,
    required this.suggestions,
  });

  final String initialLocation;
  final List<String> suggestions;

  static Future<String?> show(
    BuildContext context, {
    required String initialLocation,
    required List<String> suggestions,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => LocationPickerDialog(
        initialLocation: initialLocation,
        suggestions: suggestions,
      ),
    );
  }

  @override
  State<LocationPickerDialog> createState() => _LocationPickerDialogState();
}

class _LocationPickerDialogState extends State<LocationPickerDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialLocation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.editLocation),
      content: SingleChildScrollView(
        child: LocationInputField(
          controller: _controller,
          suggestions: widget.suggestions,
          onChanged: (_) => setState(() {}),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
