import 'package:permission_handler/permission_handler.dart';

class PermissionHandlerService {
  const PermissionHandlerService();

  Future<bool> requestRequiredPermissions() async {
    final permissions = <Permission>[
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
      Permission.nearbyWifiDevices,
      Permission.microphone,
      Permission.notification,
      Permission.storage,
      Permission.audio,
    ];

    final statuses = await permissions.request();
    return statuses.values.every((status) => status.isGranted);
  }
}
