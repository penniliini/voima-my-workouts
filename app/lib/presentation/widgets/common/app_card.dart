// Reusable card container used across all Voima screens.
// Centralizes corner radius, border, padding, and tap ripple styling.

import 'package:material_ui/material_ui.dart';
import 'package:voima/presentation/theme/app_theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  /// Accent-tinted card variant for highlights (e.g. latest workout, active set banner).
  factory AppCard.banner({
    Key? key,
    required BuildContext context,
    required Widget child,
    Color? accentColor,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    EdgeInsetsGeometry? margin,
    VoidCallback? onTap,
  }) {
    final color = accentColor ?? Theme.of(context).colorScheme.primary;
    return AppCard(
      key: key,
      padding: padding,
      margin: margin,
      backgroundColor: color.withValues(alpha: 0.10),
      borderColor: color.withValues(alpha: 0.40),
      onTap: onTap,
      child: child,
    );
  }

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusMedium);

    Widget content = Padding(
      padding: padding,
      child: child,
    );

    if (onTap != null) {
      content = InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: content,
      );
    }

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Material(
        color: backgroundColor ?? colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: borderColor ?? colorScheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    );
  }
}
