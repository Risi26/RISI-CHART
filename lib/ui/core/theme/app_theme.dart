import 'package:flutter/material.dart';

/// Custom semantic tokens for RISI CHART grids, designed so new themes can be
/// plugged in cleanly in later versions without touching screen widgets.
@immutable
class RisiPalette extends ThemeExtension<RisiPalette> {
  const RisiPalette({
    required this.canvas,
    required this.cellSurface,
    required this.cellBorder,
    required this.cellEmptySurface,
    required this.cellEmptyBorder,
    required this.centerSurface,
    required this.centerForeground,
    required this.centerBorder,
    required this.doneAccent,
    required this.doneTint,
    required this.subtleText,
    required this.divider,
    required this.progressTrack,
  });

  final Color canvas;
  final Color cellSurface;
  final Color cellBorder;
  final Color cellEmptySurface;
  final Color cellEmptyBorder;
  final Color centerSurface;
  final Color centerForeground;
  final Color centerBorder;
  final Color doneAccent;
  final Color doneTint;
  final Color subtleText;
  final Color divider;
  final Color progressTrack;

  @override
  RisiPalette copyWith({
    Color? canvas,
    Color? cellSurface,
    Color? cellBorder,
    Color? cellEmptySurface,
    Color? cellEmptyBorder,
    Color? centerSurface,
    Color? centerForeground,
    Color? centerBorder,
    Color? doneAccent,
    Color? doneTint,
    Color? subtleText,
    Color? divider,
    Color? progressTrack,
  }) {
    return RisiPalette(
      canvas: canvas ?? this.canvas,
      cellSurface: cellSurface ?? this.cellSurface,
      cellBorder: cellBorder ?? this.cellBorder,
      cellEmptySurface: cellEmptySurface ?? this.cellEmptySurface,
      cellEmptyBorder: cellEmptyBorder ?? this.cellEmptyBorder,
      centerSurface: centerSurface ?? this.centerSurface,
      centerForeground: centerForeground ?? this.centerForeground,
      centerBorder: centerBorder ?? this.centerBorder,
      doneAccent: doneAccent ?? this.doneAccent,
      doneTint: doneTint ?? this.doneTint,
      subtleText: subtleText ?? this.subtleText,
      divider: divider ?? this.divider,
      progressTrack: progressTrack ?? this.progressTrack,
    );
  }

  @override
  RisiPalette lerp(covariant RisiPalette? other, double t) {
    if (other == null) return this;
    return RisiPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      cellSurface: Color.lerp(cellSurface, other.cellSurface, t)!,
      cellBorder: Color.lerp(cellBorder, other.cellBorder, t)!,
      cellEmptySurface: Color.lerp(cellEmptySurface, other.cellEmptySurface, t)!,
      cellEmptyBorder: Color.lerp(cellEmptyBorder, other.cellEmptyBorder, t)!,
      centerSurface: Color.lerp(centerSurface, other.centerSurface, t)!,
      centerForeground: Color.lerp(centerForeground, other.centerForeground, t)!,
      centerBorder: Color.lerp(centerBorder, other.centerBorder, t)!,
      doneAccent: Color.lerp(doneAccent, other.doneAccent, t)!,
      doneTint: Color.lerp(doneTint, other.doneTint, t)!,
      subtleText: Color.lerp(subtleText, other.subtleText, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
    );
  }
}

/// Registry entry for a theme preset (ready for future theme packs in v2).
@immutable
class RisiThemePreset {
  const RisiThemePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.light,
    required this.dark,
  });

  final String id;
  final String name;
  final String subtitle;
  final ThemeData light;
  final ThemeData dark;
}

class RisiThemes {
  static const calmMinimalId = 'calm_minimal';

  static final RisiThemePreset calmMinimal = RisiThemePreset(
    id: calmMinimalId,
    name: 'Calm Minimal',
    subtitle: 'Quiet neutral canvas with muted slate-teal accents',
    light: _buildLightTheme(),
    dark: _buildDarkTheme(),
  );

  static final List<RisiThemePreset> presets = [calmMinimal];

  static RisiThemePreset byId(String id) {
    return presets.firstWhere((p) => p.id == id, orElse: () => calmMinimal);
  }

  static ThemeData _buildLightTheme() {
    const palette = RisiPalette(
      canvas: Color(0xFFF6F5F1),
      cellSurface: Color(0xFFFFFFFF),
      cellBorder: Color(0xFFE3E1DA),
      cellEmptySurface: Color(0xFFF0EFEA),
      cellEmptyBorder: Color(0xFFD5D2C9),
      centerSurface: Color(0xFF2E5458),
      centerForeground: Color(0xFFFFFFFF),
      centerBorder: Color(0xFF254448),
      doneAccent: Color(0xFF3E7D65),
      doneTint: Color(0xFFEAF3EE),
      subtleText: Color(0xFF6B706E),
      divider: Color(0xFFE6E4DD),
      progressTrack: Color(0xFFE4E2DC),
    );

    const primary = Color(0xFF2E5458);
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
      surface: palette.canvas,
    ).copyWith(
      primary: primary,
      onPrimary: Colors.white,
      surface: palette.cellSurface,
      onSurface: const Color(0xFF1F2322),
      outline: palette.cellBorder,
      error: const Color(0xFFB33A3A),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.canvas,
      extensions: const [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        foregroundColor: const Color(0xFF1F2322),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1F2322),
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.cellSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.cellBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.cellSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.cellSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.canvas,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.cellBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.cellBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1.6),
        ),
      ),
      dividerColor: palette.divider,
    );
  }

  static ThemeData _buildDarkTheme() {
    const palette = RisiPalette(
      canvas: Color(0xFF121416),
      cellSurface: Color(0xFF1B1E22),
      cellBorder: Color(0xFF2D3239),
      cellEmptySurface: Color(0xFF16181C),
      cellEmptyBorder: Color(0xFF2A2F36),
      centerSurface: Color(0xFF243B3E),
      centerForeground: Color(0xFFECF4F3),
      centerBorder: Color(0xFF4F817F),
      doneAccent: Color(0xFF6CB89B),
      doneTint: Color(0xFF1D2E28),
      subtleText: Color(0xFF969CA3),
      divider: Color(0xFF262A30),
      progressTrack: Color(0xFF2A2F36),
    );

    const primary = Color(0xFF77B2AC);
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
      surface: palette.canvas,
    ).copyWith(
      primary: primary,
      onPrimary: const Color(0xFF10201F),
      surface: palette.cellSurface,
      onSurface: const Color(0xFFECEFED),
      outline: palette.cellBorder,
      error: const Color(0xFFE06C6C),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.canvas,
      extensions: const [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        foregroundColor: const Color(0xFFECEFED),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Color(0xFFECEFED),
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.cellSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.cellBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.cellSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.cellSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.canvas,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.cellBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.cellBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1.6),
        ),
      ),
      dividerColor: palette.divider,
    );
  }
}

extension RisiThemeContext on BuildContext {
  RisiPalette get risi => Theme.of(this).extension<RisiPalette>()!;
}
