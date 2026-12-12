import 'package:flutter/foundation.dart';

class DebugSwitch {
  final failNextLoad = ValueNotifier<bool>(false);
  final failNextSave = ValueNotifier<bool>(false);
  final emptyList = ValueNotifier<bool>(false);
}
