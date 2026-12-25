import 'package:earnjoy/data/models/user.dart';
import 'package:home_widget/home_widget.dart';

/// Menyinkronkan data pengguna ke widget layar utama Android/iOS.
class WidgetSyncService {
  WidgetSyncService._();

  static const _appGroupId = 'com.example.earnjoy';

  static Future<void> updateWidget(
    User user, {
    required double todayPoints,
  }) async {
    try {
      await HomeWidget.setAppGroupId(_appGroupId);
      await HomeWidget.saveWidgetData<double>('points', user.pointBalance);
      await HomeWidget.saveWidgetData<int>('streak', user.streak);
      await HomeWidget.saveWidgetData<double>(
        'daily_target',
        user.dailyPointTarget,
      );
      await HomeWidget.saveWidgetData<double>('today_points', todayPoints);

      await HomeWidget.updateWidget(
        androidName: 'EarnJoyWidgetProvider',
        iOSName: 'EarnJoyWidget',
        qualifiedAndroidName: 'com.example.earnjoy.EarnJoyWidgetProvider',
      );
      await HomeWidget.updateWidget(
        androidName: 'EarnJoyMediumWidgetProvider',
        iOSName: 'EarnJoyWidget',
        qualifiedAndroidName: 'com.example.earnjoy.EarnJoyMediumWidgetProvider',
      );
    } catch (_) {
      // Kegagalan sinkronisasi widget bersifat non-kritis di desktop/test.
    }
  }
}
