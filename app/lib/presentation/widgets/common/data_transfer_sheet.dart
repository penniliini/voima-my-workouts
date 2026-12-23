// Modal sheet providing CSV export (via native OS share sheet) and CSV import
// (via file picker) accessible from the AppShell top bar.

import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:voima/data/transfer/workout_transfer_service.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/state/workout_provider.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';

class DataTransferSheet extends StatefulWidget {
  const DataTransferSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (_) => const DataTransferSheet(),
    );
  }

  @override
  State<DataTransferSheet> createState() => _DataTransferSheetState();
}

class _DataTransferSheetState extends State<DataTransferSheet> {
  bool _isBusy = false;

  Future<void> _exportCsv() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final transfer = context.read<WorkoutTransferService>();

    setState(() => _isBusy = true);
    try {
      final csvContent = await transfer.exportCompletedToCsv();
      if (csvContent == null) {
        if (mounted) Navigator.of(context).pop();
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportCsvEmpty)));
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final file = File(p.join(tempDir.path, 'voima_workouts_$stamp.csv'));
      await file.writeAsString(csvContent, encoding: utf8);

      if (mounted) Navigator.of(context).pop();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/csv')],
          subject: 'Voima Workouts ($stamp)',
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _exportProgramsCsv() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final transfer = context.read<WorkoutTransferService>();

    setState(() => _isBusy = true);
    try {
      final csvContent = await transfer.exportProgramsToCsv();
      if (csvContent == null) {
        if (mounted) Navigator.of(context).pop();
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.exportProgramsEmpty)),
        );
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final file = File(p.join(tempDir.path, 'voima_programs_$stamp.csv'));
      await file.writeAsString(csvContent, encoding: utf8);

      if (mounted) Navigator.of(context).pop();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/csv')],
          subject: 'Voima Programs ($stamp)',
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _importCsv() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final transfer = context.read<WorkoutTransferService>();
    final workoutProvider = context.read<WorkoutProvider>();
    final exerciseProvider = context.read<ExerciseProvider>();

    setState(() => _isBusy = true);
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv'],
      );
      if (files.isEmpty) return;

      final file = files.first;
      final filePath = file.path;
      if (filePath == null) return;
      final content = await File(filePath).readAsString(encoding: utf8);

      final result = await transfer.importAutoCsv(content);
      await workoutProvider.loadAll();
      await exerciseProvider.loadAll();

      if (mounted) Navigator.of(context).pop();
      final message = result.isPrograms
          ? l10n.importProgramsSuccessSummary(
              result.programSummary!.programsImported,
              result.programSummary!.exercisesLinked,
              result.programSummary!.rowsSkipped,
            )
          : l10n.importSuccessSummary(
              result.workoutSummary!.sessionsImported,
              result.workoutSummary!.setsImported,
              result.workoutSummary!.rowsSkipped,
            );
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (mounted) Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.importFailedMessage)),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.dataTransferTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          if (_isBusy)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            AppCard(
              padding: EdgeInsets.zero,
              onTap: _exportCsv,
              child: ListTile(
                leading: const Icon(Icons.upload_file_outlined),
                title: Text(l10n.exportCsvTitle),
                subtitle: Text(l10n.exportCsvSubtitle),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
            const SizedBox(height: 10),
            AppCard(
              padding: EdgeInsets.zero,
              onTap: _exportProgramsCsv,
              child: ListTile(
                leading: const Icon(Icons.list_alt_outlined),
                title: Text(l10n.exportProgramsCsvTitle),
                subtitle: Text(l10n.exportProgramsCsvSubtitle),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
            const SizedBox(height: 10),
            AppCard(
              padding: EdgeInsets.zero,
              onTap: _importCsv,
              child: ListTile(
                leading: const Icon(Icons.download_outlined),
                title: Text(l10n.importCsvTitle),
                subtitle: Text(l10n.importCsvSubtitle),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
