// Compact modal sheet for starting or controlling the workout countdown timer.
// Supports exercise rest suggestion, quick presets, custom min:sec, pause/resume, and +15s.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/state/workout_timer_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';

class WorkoutTimerSheet extends StatefulWidget {
  const WorkoutTimerSheet({
    super.key,
    this.suggestedSeconds,
  });

  final int? suggestedSeconds;

  static Future<void> show(
    BuildContext context, {
    int? suggestedSeconds,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => WorkoutTimerSheet(suggestedSeconds: suggestedSeconds),
    );
  }

  @override
  State<WorkoutTimerSheet> createState() => _WorkoutTimerSheetState();
}

class _WorkoutTimerSheetState extends State<WorkoutTimerSheet> {
  static const List<int> _presets = [30, 45, 60, 90, 120, 180];

  late final TextEditingController _minController;
  late final TextEditingController _secController;

  @override
  void initState() {
    super.initState();
    final initial = widget.suggestedSeconds ??
        context.read<WorkoutTimerProvider>().lastDurationSeconds;
    final parts = WorkoutFormatters.splitRestSeconds(initial);
    _minController = TextEditingController(
      text: parts.minutes > 0 ? parts.minutes.toString() : '',
    );
    _secController = TextEditingController(
      text: parts.seconds > 0 ? parts.seconds.toString() : '',
    );
  }

  @override
  void dispose() {
    _minController.dispose();
    _secController.dispose();
    super.dispose();
  }

  void _startCustom() {
    final mins = int.tryParse(_minController.text.trim());
    final secs = int.tryParse(_secController.text.trim());
    final total = WorkoutFormatters.toTotalRestSeconds(
      minutes: mins,
      seconds: secs,
    );
    if (total == null || total <= 0) return;
    context.read<WorkoutTimerProvider>().start(total);
    Navigator.of(context).pop();
  }

  void _startPreset(int seconds) {
    context.read<WorkoutTimerProvider>().start(seconds);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final timer = context.watch<WorkoutTimerProvider>();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final suggested = widget.suggestedSeconds;
    final presets = <int>[
      if (suggested != null && suggested > 0 && !_presets.contains(suggested))
        suggested,
      ..._presets,
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.timer_outlined),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.timerTitle,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          if (timer.isActive) ...[
            const SizedBox(height: 12),
            Center(
              child: Text(
                WorkoutFormatters.formatClockDuration(timer.remainingSeconds),
                style: theme.textTheme.displayMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: timer.isRunning ? l10n.timerPause : l10n.timerResume,
                    icon: timer.isRunning ? Icons.pause : Icons.play_arrow,
                    onPressed:
                        timer.isRunning ? timer.pause : timer.resume,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: '+15 s',
                    isOutlined: true,
                    onPressed: () => timer.addSeconds(15),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  tooltip: l10n.timerStop,
                  onPressed: () {
                    timer.stop();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.stop),
                ),
              ],
            ),
            const Divider(height: 28),
          ] else
            const SizedBox(height: 12),
          Text(
            l10n.timerQuickPresets,
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets.map((sec) {
              final isSuggested = suggested != null && sec == suggested;
              final label = WorkoutFormatters.formatClockDuration(sec);
              return ActionChip(
                avatar: isSuggested
                    ? Icon(
                        Icons.star_outline,
                        size: 16,
                        color: theme.colorScheme.primary,
                      )
                    : null,
                label: Text(label),
                onPressed: () => _startPreset(sec),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.timerCustomLabel,
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppTextFormField(
                  controller: _minController,
                  keyboardType: TextInputType.number,
                  labelText: l10n.durationMinColumnLabel,
                  hintText: '1',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppTextFormField(
                  controller: _secController,
                  keyboardType: TextInputType.number,
                  labelText: l10n.durationSecColumnLabel,
                  hintText: '30',
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _startCustom,
                icon: const Icon(Icons.play_arrow),
                label: Text(l10n.timerStart),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
