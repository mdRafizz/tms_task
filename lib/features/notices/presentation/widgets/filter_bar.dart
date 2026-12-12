import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice_filter.dart';
import '../utils/formatters.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
  });

  final NoticeFilter selected;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sp = context.spacing;
    final locale = context.locale.toString();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sp.lg, vertical: sp.sm),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(
          spacing: sp.sm,
          runSpacing: sp.xs,
          children: [
            for (final f in NoticeFilter.values)
              ChoiceChip(
                showCheckmark: false,
                selected: f == selected,
                selectedColor: scheme.primary,
                label: Text(
                  f == NoticeFilter.unread && unreadCount > 0
                      ? '${'filters.unread'.tr()} (${formatNumber(unreadCount, locale)})'
                      : 'filters.${f.name}'.tr(),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: f == selected ? scheme.onPrimary : scheme.onSurface,
                  ),
                ),
                onSelected: (_) => onSelected(f),
              ),
          ],
        ),
      ),
    );
  }
}
