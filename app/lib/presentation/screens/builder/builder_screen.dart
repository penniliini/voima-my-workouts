import 'package:material_ui/material_ui.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/widgets/common/empty_state_view.dart';

/// Allows creating and editing planned workout templates.
class BuilderScreen extends StatelessWidget {
  const BuilderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyStateView(
      icon: Icons.playlist_add,
      title: l10n.builderTitle,
      subtitle: l10n.builderEmptySubtitle,
    );
  }
}
