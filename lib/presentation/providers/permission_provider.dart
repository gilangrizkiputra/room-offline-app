import 'package:flutter/foundation.dart';

import '../../core/services/permission_handler_service.dart';

class PermissionProvider extends ChangeNotifier {
  PermissionProvider(this._service);

  final PermissionHandlerService _service;

  bool _granted = false;
  bool _requesting = false;
  bool _hasRequested = false;

  bool get granted => _granted;
  bool get requesting => _requesting;
  bool get hasRequested => _hasRequested;

  Future<void> requestAll() async {
    _requesting = true;
    notifyListeners();
    _granted = await _service.requestRequiredPermissions();
    _requesting = false;
    _hasRequested = true;
    notifyListeners();
  }
}
