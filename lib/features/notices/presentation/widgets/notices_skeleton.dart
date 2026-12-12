import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class NoticesSkeleton extends StatefulWidget {
  const NoticesSkeleton({super.key});

  @override
  State<NoticesSkeleton> createState() => _NoticesSkeletonState();
}

class _NoticesSkeletonState extends State<NoticesSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: 0.45,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.spacing;
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;

    Widget block(double? width, double height, double radius) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );

    return Semantics(
      label: 'states.loading'.tr(),
      child: FadeTransition(
        opacity: _opacity,
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(sp.lg),
          itemCount: 6,
          separatorBuilder: (context, index) => SizedBox(height: sp.lg),
          itemBuilder: (context, index) => Row(
            children: [
              block(48, 48, sp.md),
              SizedBox(width: sp.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    block(double.infinity, 14, 6),
                    SizedBox(height: sp.sm),
                    block(120, 12, 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
