// Root navigation scaffold hosting the 4 main tabs (Workouts, History, Templates, Exercises)
// with shared AppBar titles and tab-specific actions.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/exercise_form_sheet.dart';
import 'package:voima/presentation/screens/exercises/exercises_screen.dart';
import 'package:voima/presentation/screens/history/history_screen.dart';
import 'package:voima/presentation/screens/templates/templates_screen.dart';
import 'package:voima/presentation/screens/workouts/workouts_screen.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/widgets/common/data_transfer_sheet.dart';

/// Shared root scaffold hosting the 4 main navigation tabs.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    WorkoutsScreen(),
    HistoryScreen(),
    TemplatesScreen(),
    ExercisesScreen(),
  ];

  String _titleForIndex(int index, AppLocalizations l10n) {
    return switch (index) {
      0 => l10n.workoutsTitle,
      1 => l10n.historyTitle,
      2 => l10n.templatesTitle,
      3 => l10n.exercisesTitle,
      _ => l10n.appTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForIndex(_selectedIndex, l10n)),
        actions: [
          IconButton(
            tooltip: l10n.dataTransferTooltip,
            onPressed: () => DataTransferSheet.show(context),
            icon: const Icon(Icons.import_export),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      floatingActionButton: _selectedIndex == 3
          ? FloatingActionButton.extended(
              onPressed: () {
                final selectedGroup =
                    context.read<ExerciseProvider>().selectedGroupId;
                ExerciseFormSheet.show(
                  context,
                  initialGroupId: selectedGroup,
                );
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.addExercise),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.fitness_center_outlined),
            selectedIcon: const Icon(Icons.fitness_center),
            label: l10n.navWorkouts,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: l10n.navHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.playlist_add_outlined),
            selectedIcon: const Icon(Icons.playlist_add),
            label: l10n.navTemplates,
          ),
          NavigationDestination(
            icon: const Icon(Icons.category_outlined),
            selectedIcon: const Icon(Icons.category),
            label: l10n.navExercises,
          ),
        ],
      ),
    );
  }
}
