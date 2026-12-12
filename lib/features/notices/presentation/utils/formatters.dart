import 'package:easy_localization/easy_localization.dart';

String formatNumber(int value, String localeName) =>
    NumberFormat.decimalPattern(localeName).format(value);

String relativeTime(DateTime published, DateTime now, String localeName) {
  final diff = now.difference(published);
  if (diff.inMinutes < 1) return 'time.just_now'.tr();
  if (diff.inMinutes < 60) {
    return 'time.min_ago'.tr(args: [formatNumber(diff.inMinutes, localeName)]);
  }
  if (diff.inHours < 24) {
    return 'time.h_ago'.tr(args: [formatNumber(diff.inHours, localeName)]);
  }
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(published.year, published.month, published.day)).inDays;
  if (days == 1) return 'time.yesterday'.tr();
  return DateFormat.E(localeName).format(published);
}
