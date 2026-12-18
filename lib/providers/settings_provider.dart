import 'package:flutter/material.dart';

import '../services/storage/local_storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  bool _notificationsEnabled = true;
  bool _statusUpdatesEnabled = true;
  bool _nearbyHazardsEnabled = true;
  String _language = 'English';

  bool get notificationsEnabled => _notificationsEnabled;
  bool get statusUpdatesEnabled => _statusUpdatesEnabled;
  bool get nearbyHazardsEnabled => _nearbyHazardsEnabled;
  String get language => _language;

  Future<void> loadSettings() async {
    final storage = LocalStorageService.instance;

    _notificationsEnabled = await storage.getNotificationsEnabled();

    _statusUpdatesEnabled = await storage.getStatusUpdatesEnabled();

    _nearbyHazardsEnabled = await storage.getNearbyHazardsEnabled();

    _language = await storage.getLanguage();

    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;

    await LocalStorageService.instance.saveNotificationsEnabled(value);

    notifyListeners();
  }

  Future<void> setStatusUpdatesEnabled(bool value) async {
    _statusUpdatesEnabled = value;

    await LocalStorageService.instance.saveStatusUpdatesEnabled(value);

    notifyListeners();
  }

  Future<void> setNearbyHazardsEnabled(bool value) async {
    _nearbyHazardsEnabled = value;

    await LocalStorageService.instance.saveNearbyHazardsEnabled(value);

    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    _language = value;

    await LocalStorageService.instance.saveLanguage(value);

    notifyListeners();
  }
}
