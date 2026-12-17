import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/sensor_repository.dart';
import '../models/sensor.dart';

class AppState extends ChangeNotifier {
  AppState(this._repository, {this.startupNotice}) {
    _start();
  }

  final SensorRepository _repository;
  final String? startupNotice;

  SystemSnapshot _snapshot = SystemSnapshot.empty();
  StreamSubscription<SystemSnapshot>? _subscription;
  final Set<String> _readAlertIds = {};
  bool _loading = true;
  String? _error;
  bool _disposed = false;

  SystemSnapshot get snapshot => _snapshot;
  bool get loading => _loading;
  String? get error => _error;

  List<AlertEvent> get alerts {
    final active = <AlertEvent>[];
    for (final reading in _snapshot.readings.values) {
      if (reading.status == SensorStatus.warning ||
          reading.status == SensorStatus.critical) {
        active.add(
          AlertEvent(
            id: 'active-${reading.kind.id}',
            kind: reading.kind,
            title: '${reading.kind.name} fuera de rango',
            detail:
                'La lectura actual es ${reading.formattedWithUnit}. Revisa el '
                'sensor, su ubicación y el estado del agua.',
            occurredAt: reading.updatedAt,
            resolved: false,
            unread: true,
          ),
        );
      }
    }
    return [...active, ..._snapshot.alerts];
  }

  bool isUnread(AlertEvent alert) =>
      alert.unread && !_readAlertIds.contains(alert.id);

  int get unreadCount => alerts.where(isUnread).length;

  void markAlertRead(String id) {
    if (_readAlertIds.add(id)) notifyListeners();
  }

  void markAllAlertsRead() {
    var changed = false;
    for (final alert in alerts) {
      if (_readAlertIds.add(alert.id)) changed = true;
    }
    if (changed) notifyListeners();
  }

  void _start() {
    _subscription = _repository.watchSystem().listen(
      (snapshot) {
        if (_disposed) return;
        _snapshot = snapshot;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error, StackTrace stackTrace) {
        if (_disposed) return;
        _loading = false;
        _error = 'No se pudieron leer los datos del sistema: $error';
        notifyListeners();
      },
    );
  }

  Future<void> refresh() async {
    try {
      await _repository.refresh();
      _error = null;
    } catch (error) {
      _error = 'No se pudo actualizar: $error';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _repository.dispose();
    super.dispose();
  }
}
