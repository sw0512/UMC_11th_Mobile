import 'package:flutter/foundation.dart';

import '../data/services/app_info_service.dart';

class AboutViewModel extends ChangeNotifier {
  AboutViewModel(this.service);
  final AppInfoService service;
  String? version;
  String? error;
  bool loading = false;
  bool _disposed = false;
  Future<void> load() async {
    if (loading || _disposed) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final label = await service.getVersionLabel();
      if (!_disposed) version = label;
    } catch (_) {
      if (!_disposed) error = '버전을 불러오지 못했어요.';
    }
    if (!_disposed) {
      loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
