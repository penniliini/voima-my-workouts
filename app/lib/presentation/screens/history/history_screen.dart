// Renders the Workout History tab listing completed sessions chronologically.
// Placeholder view until Step 6 wires session detail and history inspection.

import 'package:material_ui/material_ui.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/widgets/common/empty_state_view.dart';

/// Displays chronological history of completed workout sessions.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyStateView(
      icon: Icons.history,
      title: l10n.historyTitle,
      subtitle: l10n.historyEmptySubtitle,
    );
  }
}
