import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme_context.dart';

/// A centred icon, title, message and optional button, used for the empty,
/// "all caught up" and error states.
///
/// It is always scrollable, so pull to refresh works even when there is
/// nothing in the list.
class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.isError = false,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool isError;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final colors = context.colors;
    final circle = s.xxl * 2 + s.sm;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: s.xxl, vertical: s.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: circle,
                    height: circle,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isError
                          ? colors.errorContainer
                          : colors.primaryContainer,
                    ),
                    child: Icon(
                      icon,
                      size: s.xxl + s.xs,
                      color: isError ? colors.error : colors.primary,
                    ),
                  ),
                  SizedBox(height: s.lg),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: s.xs),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.palette.mutedText,
                    ),
                  ),
                  if (actionLabel != null && onAction != null) ...[
                    SizedBox(height: s.lg),
                    FilledButton(
                      onPressed: onAction,
                      child: Text(actionLabel!),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
