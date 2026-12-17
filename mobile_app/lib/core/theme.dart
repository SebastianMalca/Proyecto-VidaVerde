import 'package:flutter/material.dart';

import '../models/sensor.dart';

class AppColors {
  AppColors._();

  static const background = Color(0xFFF3F6F0);
  static const backgroundDeep = Color(0xFFE8EFE5);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFF8FAF6);

  static const ink = Color(0xFF14251C);
  static const inkSoft = Color(0xFF3D5147);
  static const muted = Color(0xFF74847A);
  static const mutedLight = Color(0xFF9AAA9F);
  static const line = Color(0xFFE5ECE0);
  static const lineStrong = Color(0xFFD6E1D3);

  static const green950 = Color(0xFF0E3425);
  static const green900 = Color(0xFF123F2D);
  static const green800 = Color(0xFF174D37);
  static const green700 = Color(0xFF1C6245);
  static const green600 = Color(0xFF247D59);

  static const mint = Color(0xFFDDF2E5);
  static const mintDeep = Color(0xFFC9EBD8);
  static const teal = Color(0xFF2F9D78);
  static const tealDark = Color(0xFF1F7C5E);
  static const aqua = Color(0xFF5EC6C0);

  static const blue = Color(0xFF4F90C8);
  static const blueSoft = Color(0xFFE6F1FB);
  static const coral = Color(0xFFE8815C);
  static const coralSoft = Color(0xFFFCEEE7);
  static const amber = Color(0xFFD9952F);
  static const amberSoft = Color(0xFFFDF3DF);
  static const red = Color(0xFFCF4B46);
  static const redSoft = Color(0xFFFBE9E7);

  static const warningInk = Color(0xFFA06A13);
  static const criticalInk = Color(0xFFB23D38);
  static const okInk = Color(0xFF267A5B);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [green900, green800, green700],
    stops: [0.0, 0.45, 1.0],
  );

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [green700, green600],
  );

  static const avatarGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE3A25D), Color(0xFFD97745)],
  );

  static const cardShadow = [
    BoxShadow(
      color: Color(0x0D173B28),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.green700,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.green700,
      secondary: AppColors.teal,
      surface: AppColors.surface,
      error: AppColors.red,
    ),
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    dividerColor: AppColors.line,
    splashFactory: InkRipple.splashFactory,
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.green900,
      contentTextStyle: TextStyle(color: Color(0xFFEFFFF6), fontSize: 12),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

extension SensorVisuals on SensorKind {
  IconData get icon => switch (this) {
        SensorKind.ph => Icons.water_drop_outlined,
        SensorKind.temperature => Icons.thermostat_rounded,
        SensorKind.humidity => Icons.waves_rounded,
        SensorKind.tds => Icons.science_outlined,
        SensorKind.waterDistance => Icons.speed_rounded,
      };

  Color get accent => switch (this) {
        SensorKind.ph => AppColors.teal,
        SensorKind.temperature => AppColors.coral,
        SensorKind.humidity => AppColors.blue,
        SensorKind.tds => AppColors.amber,
        SensorKind.waterDistance => AppColors.blue,
      };

  Color get soft => switch (this) {
        SensorKind.ph => const Color(0xFFE2F4EC),
        SensorKind.temperature => AppColors.coralSoft,
        SensorKind.humidity => AppColors.blueSoft,
        SensorKind.tds => AppColors.amberSoft,
        SensorKind.waterDistance => AppColors.blueSoft,
      };
}

extension SensorStatusVisuals on SensorStatus {
  Color get foreground => switch (this) {
        SensorStatus.optimal => AppColors.okInk,
        SensorStatus.warning => AppColors.warningInk,
        SensorStatus.critical => AppColors.criticalInk,
        SensorStatus.offline => const Color(0xFF6F7F75),
      };

  Color get background => switch (this) {
        SensorStatus.optimal => AppColors.mint,
        SensorStatus.warning => AppColors.amberSoft,
        SensorStatus.critical => AppColors.redSoft,
        SensorStatus.offline => const Color(0xFFEDF1EB),
      };

  Color get dot => switch (this) {
        SensorStatus.optimal => AppColors.teal,
        SensorStatus.warning => AppColors.amber,
        SensorStatus.critical => AppColors.red,
        SensorStatus.offline => AppColors.mutedLight,
      };
}
