import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';
import '../../domain/notice_category.dart';
import '../utils/formatters.dart';

IconData _iconFor(NoticeCategory c) => switch (c) {
  NoticeCategory.exams => Icons.campaign_outlined,
  NoticeCategory.classes => Icons.videocam_outlined,
  NoticeCategory.general => Icons.description_outlined,
};

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.now,
    required this.onTap,
  });

  final Notice notice;
  final bool expanded;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sp = context.spacing;
    final locale = context.locale;
    final lang = locale.languageCode;
    final unread = !notice.isRead;
    final radius = BorderRadius.circular(sp.radius);

    return Semantics(
      button: true,
      expanded: expanded,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: unread || expanded ? 1 : 0.6,
        child: Material(
          color: unread ? scheme.primaryContainer : scheme.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: unread ? scheme.primary : scheme.outlineVariant,
              width: unread ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(sp.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(sp.md),
                    ),
                    child: Icon(
                      _iconFor(notice.category),
                      color: scheme.primary,
                    ),
                  ),
                  SizedBox(width: sp.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notice.title(lang),
                          style: text.titleSmall?.copyWith(
                            fontWeight: unread
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: sp.xs),
                        Text(
                          '${relativeTime(notice.publishedAt, now, locale.toString())}'
                          ' · ${'category.${notice.category.name}'.tr()}',
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          alignment: Alignment.topLeft,
                          child: expanded
                              ? Padding(
                                  padding: EdgeInsets.only(top: sp.md),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notice.body(lang),
                                        style: text.bodyMedium,
                                      ),
                                      if (notice.hasAttachment) ...[
                                        SizedBox(height: sp.sm),
                                        Chip(
                                          avatar: const Icon(
                                            Icons.attach_file,
                                            size: 16,
                                          ),
                                          label: Text(
                                            'notices.attachment'.tr(),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ],
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                      ],
                    ),
                  ),
                  if (unread) ...[
                    SizedBox(width: sp.sm),
                    _NewPill(label: 'notices.new'.tr()),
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

class _NewPill extends StatelessWidget {
  const _NewPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: scheme.onPrimary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: scheme.onPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
