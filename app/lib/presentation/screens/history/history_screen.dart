// Renders the Workout History tab listing completed sessions chronologically
// with a shared search field to filter past workouts by name.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/history/session_detail_screen.dart';
import 'package:voima/presentation/state/workout_provider.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/app_page_container.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';
import 'package:voima/presentation/widgets/common/empty_state_view.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final provider = context.watch<WorkoutProvider>();
    final allCompleted = provider.completedSessions;
    final filtered = provider.filterCompletedSessions(_query);

    if (allCompleted.isEmpty) {
      return EmptyStateView(
        icon: Icons.history,
        title: l10n.historyTitle,
        subtitle: l10n.historyEmptySubtitle,
      );
    }

    return AppPageContainer(
      header: AppTextFormField(
        controller: _searchController,
        labelText: l10n.searchHistoryHint,
        prefixIcon: Icons.search,
        suffixIcon: _query.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
                icon: const Icon(Icons.close),
              )
            : null,
        onChanged: (value) => setState(() => _query = value),
      ),
      child: filtered.isEmpty
          ? Center(
              child: Text(
                l10n.noMatchingWorkouts,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          : ListView.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final session = filtered[index];
                final startedAt = session.startedAt;
                final finishedAt = session.finishedAt;
                final duration = (startedAt != null && finishedAt != null)
                    ? WorkoutFormatters.durationInMinutes(
                        startedAt,
                        finishedAt,
                      )
                    : null;

                final metaParts = <String>[
                  if (startedAt != null)
                    '${WorkoutFormatters.formatDate(startedAt)} · ${WorkoutFormatters.formatTime(startedAt)}',
                  if (duration != null) l10n.durationShort(duration),
                  if (session.location.isNotEmpty) session.location,
                ];

                return AppCard(
                  padding: EdgeInsets.zero,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            SessionDetailScreen(sessionId: session.id!),
                      ),
                    );
                  },
                  child: ListTile(
                    title: Text(session.name),
                    subtitle: Text(metaParts.join(' · ')),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                );
              },
            ),
    );
  }
}
