import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.accent,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color? accent;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sp = context.spacing;
    final color = accent ?? scheme.primary;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(sp.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.14),
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            SizedBox(height: sp.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            SizedBox(height: sp.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              SizedBox(height: sp.lg),
              FilledButton(
                onPressed: onRetry,
                child: Text('actions.retry'.tr()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key});

  @override
  Widget build(BuildContext context) => StatusView(
    icon: Icons.campaign_outlined,
    title: 'states.empty_title'.tr(),
    message: 'states.empty_body'.tr(),
  );
}

class CaughtUpView extends StatelessWidget {
  const CaughtUpView({super.key});

  @override
  Widget build(BuildContext context) => StatusView(
    icon: Icons.check_circle_outline,
    title: 'states.caught_up_title'.tr(),
    message: 'states.caught_up_body'.tr(),
  );
}

class CategoryEmptyView extends StatelessWidget {
  const CategoryEmptyView({super.key});

  @override
  Widget build(BuildContext context) => StatusView(
    icon: Icons.inbox_outlined,
    title: 'states.category_empty_title'.tr(),
    message: 'states.category_empty_body'.tr(),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StatusView(
    icon: Icons.warning_amber_rounded,
    accent: Theme.of(context).colorScheme.error,
    title: 'states.error_title'.tr(),
    message: 'states.error_body'.tr(),
    onRetry: onRetry,
  );
}
