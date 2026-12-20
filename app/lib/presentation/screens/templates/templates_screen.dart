// Renders the Workout Templates tab with a top "Add new program" action
// and a drag-reorderable list of saved workout templates.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/models/workout_template.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/templates/template_detail_screen.dart';
import 'package:voima/presentation/screens/templates/template_editor_screen.dart';
import 'package:voima/presentation/state/workout_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/empty_state_view.dart';

class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});

  void _openNewEditor(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const TemplateEditorScreen(),
      ),
    );
  }

  void _openDetail(BuildContext context, WorkoutTemplate template) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TemplateDetailScreen(templateId: template.id!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<WorkoutProvider>();
    final templates = provider.templates;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: AppButton(
            label: l10n.addProgram,
            icon: Icons.add,
            onPressed: () => _openNewEditor(context),
          ),
        ),
        Expanded(
          child: templates.isEmpty
              ? EmptyStateView(
                  icon: Icons.playlist_add,
                  title: l10n.templatesTitle,
                  subtitle: l10n.templatesEmptySubtitle,
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: templates.length,
                  onReorderItem: provider.reorderTemplates,
                  itemBuilder: (context, index) {
                    final template = templates[index];
                    final exerciseCount =
                        provider.exercisesForTemplate(template.id!).length;

                    return AppCard(
                      key: ValueKey(template.id),
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: EdgeInsets.zero,
                      onTap: () => _openDetail(context, template),
                      child: ListTile(
                        leading: ReorderableDragStartListener(
                          index: index,
                          child: Icon(
                            Icons.drag_handle,
                            semanticLabel: l10n.dragToReorderHint,
                          ),
                        ),
                        title: Text(template.name),
                        subtitle: Text(
                          l10n.exercisesCountSummary(exerciseCount),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
