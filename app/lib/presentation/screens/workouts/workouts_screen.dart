import 'package:material_ui/material_ui.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/widgets/common/empty_state_view.dart';

/// Displays planned workouts and the Free Workout entry point.
class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyStateView(
      icon: Icons.fitness_center,
      title: l10n.workoutsTitle,
      subtitle: l10n.workoutsEmptySubtitle,
    );
  }
}
