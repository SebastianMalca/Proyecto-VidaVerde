import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'data/sensor_repository.dart';
import 'screens/shell_screen.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';

class VidaVerdeApp extends StatefulWidget {
  const VidaVerdeApp({
    super.key,
    required this.repository,
    this.startupNotice,
  });

  final SensorRepository repository;
  final String? startupNotice;

  @override
  State<VidaVerdeApp> createState() => _VidaVerdeAppState();
}

class _VidaVerdeAppState extends State<VidaVerdeApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppState(
      widget.repository,
      startupNotice: widget.startupNotice,
    );
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'VidaVerde',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const ShellScreen(),
      ),
    );
  }
}
