import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/debug/debug_switch.dart';

Future<void> showDebugSheet(BuildContext context, DebugSwitch debug) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'debug.title'.tr(),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          _Tile(label: 'debug.fail_load'.tr(), notifier: debug.failNextLoad),
          _Tile(label: 'debug.fail_save'.tr(), notifier: debug.failNextSave),
          _Tile(label: 'debug.empty'.tr(), notifier: debug.emptyList),
        ],
      ),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.notifier});

  final String label;
  final ValueNotifier<bool> notifier;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: notifier,
    builder: (context, value, child) => SwitchListTile(
      title: Text(label),
      value: value,
      onChanged: (v) => notifier.value = v,
    ),
  );
}
