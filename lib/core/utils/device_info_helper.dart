import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoHelper {
  static final DeviceInfoPlugin _plugin = DeviceInfoPlugin();

  static Future<({String deviceType, String deviceName})>
  getDeviceInfo() async {
    if (Platform.isAndroid) {
      final info = await _plugin.androidInfo;

      final isTV = info.systemFeatures.contains(
        'android.hardware.type.television',
      );

      final isTablet = info.model.toLowerCase().contains('tablet');

      final deviceType = isTV ? 'tv' : (isTablet ? 'tablet' : 'mobile');

      final deviceName = '${info.manufacturer} ${info.model}';

      return (deviceType: deviceType, deviceName: deviceName);
    }

    if (Platform.isIOS) {
      final info = await _plugin.iosInfo;

      final deviceType = info.model.toLowerCase().contains('ipad')
          ? 'tablet'
          : 'mobile';

      final deviceName = info.utsname.machine;

      return (deviceType: deviceType, deviceName: deviceName);
    }

    return (deviceType: 'unknown', deviceName: 'unknown');
  }
}
