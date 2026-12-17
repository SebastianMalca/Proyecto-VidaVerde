import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

import '../core/app_config.dart';
import '../models/sensor.dart';
import 'sensor_repository.dart';

/// Repositorio real. Escucha el nodo `vidaverde` en Firebase Realtime
/// Database y va acumulando el historial de la sesión.
class FirebaseSensorRepository implements SensorRepository {
  FirebaseSensorRepository({FirebaseDatabase? database})
      : _root = (database ?? FirebaseDatabase.instance).ref(AppConfig.databaseRoot);

  final DatabaseReference _root;
  final _controller = StreamController<SystemSnapshot>.broadcast();
  final Map<SensorKind, List<SensorPoint>> _history = {};

  SystemSnapshot _latest = SystemSnapshot.empty();
  StreamSubscription<DatabaseEvent>? _subscription;
  bool _started = false;

  @override
  Stream<SystemSnapshot> watchSystem() async* {
    _start();
    yield _latest;
    yield* _controller.stream;
  }

  @override
  Future<void> refresh() async {
    // Fuerza una lectura inmediata del nodo.
    await _root.get();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }

  void _start() {
    if (_started) return;
    _started = true;
    _subscription = _root.onValue.listen(
      _handleEvent,
      onError: (Object error, StackTrace stackTrace) {
        if (!_controller.isClosed) {
          _controller.addError(error, stackTrace);
        }
      },
    );
  }

  void _handleEvent(DatabaseEvent event) {
    final raw = event.snapshot.value;
    if (raw is! Map) return;

    final now = DateTime.now();
    final root = Map<dynamic, dynamic>.from(raw);
    final deviceRaw = root['device'];
    final device = deviceRaw is Map
        ? Map<dynamic, dynamic>.from(deviceRaw)
        : const <dynamic, dynamic>{};

    var online = true;
    final onlineValue = device['online'];
    if (onlineValue is bool) online = onlineValue;

    final lastSeen = _toInt(device['lastSeen'] ?? device['last_seen']);
    if (lastSeen != null) {
      final lastSeenTime = DateTime.fromMillisecondsSinceEpoch(lastSeen);
      if (now.difference(lastSeenTime) > const Duration(minutes: 5)) {
        online = false;
      }
    }

    final sensorsRaw = root['sensors'];
    final sensors = sensorsRaw is Map
        ? Map<dynamic, dynamic>.from(sensorsRaw)
        : <dynamic, dynamic>{};

    final readings = <SensorKind, SensorReading>{};
    for (final kind in SensorKind.values) {
      dynamic node;
      for (final key in kind.aliases) {
        if (sensors.containsKey(key)) {
          node = sensors[key];
          break;
        }
      }
      if (node == null) continue;

      double? value;
      DateTime? timestamp;
      var readingOnline = online;

      if (node is num) {
        value = node.toDouble();
      } else if (node is String) {
        value = double.tryParse(node);
      } else if (node is Map) {
        value = _toDouble(node['value'] ?? node['valor']);
        final millis = _toInt(
          node['updatedAt'] ?? node['timestamp'] ?? node['time'],
        );
        if (millis != null) {
          timestamp = DateTime.fromMillisecondsSinceEpoch(millis);
        }
        final nodeOnline = node['online'];
        if (nodeOnline is bool) readingOnline = readingOnline && nodeOnline;
      }

      if (value == null) continue;
      final readingTime = timestamp ?? now;
      readings[kind] = SensorReading(
        kind: kind,
        value: value,
        updatedAt: readingTime,
        online: readingOnline,
      );

      final history = _history.putIfAbsent(kind, () => <SensorPoint>[]);
      final shouldAppend = history.isEmpty ||
          readingTime.isAfter(history.last.time) ||
          value != history.last.value;
      if (shouldAppend) {
        history.add(SensorPoint(time: readingTime, value: value));
        final cutoff = now.subtract(const Duration(days: 31));
        history.removeWhere((point) => point.time.isBefore(cutoff));
        if (history.length > 12000) {
          history.removeRange(0, 2000);
        }
      }
    }

    if (readings.isEmpty) return;

    final newest = readings.values
        .map((reading) => reading.updatedAt)
        .reduce((a, b) => a.isAfter(b) ? a : b);

    _latest = SystemSnapshot(
      readings: readings,
      history: _history,
      alerts: const [],
      deviceOnline: online,
      updatedAt: newest,
      deviceName: device['name'] is String
          ? device['name'] as String
          : AppConfig.deviceName,
    );

    if (!_controller.isClosed) {
      _controller.add(_latest);
    }
  }

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
