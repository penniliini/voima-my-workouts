// Shared responsive page wrapper centralizing horizontal page margins,
// optional top header spacing, and desktop max-width constraints across screens.

import 'package:material_ui/material_ui.dart';

class AppPageContainer extends StatelessWidget {
  const AppPageContainer({
    super.key,
    this.header,
    required this.child,
    this.maxWidth = 640,
    this.bottomPadding = 16,
  });

  static const double horizontalMargin = 16;
  static const double topMargin = 12;
  static const double headerGap = 12;

  final Widget? header;
  final Widget child;
  final double maxWidth;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final content = header != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header!,
              const SizedBox(height: headerGap),
              Expanded(child: child),
            ],
          )
        : child;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalMargin,
            topMargin,
            horizontalMargin,
            bottomPadding,
          ),
          child: content,
        ),
      ),
    );
  }
}
