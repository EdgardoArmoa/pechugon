import 'package:onesignal_flutter/onesignal_flutter.dart';

class NotifHelper {
  NotifHelper._();

  static Future<void> initNotif() async {
    await OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

    OneSignal.initialize("60e1b77f-16d2-4a9e-8deb-df04af191b4c");

    OneSignal.Notifications.requestPermission(true);
  }
}
