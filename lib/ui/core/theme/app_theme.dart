import 'package:flutter/material.dart';

/// Custom semantic tokens for RISI CHART grids, designed so new themes plug in
/// cleanly without touching screen widgets.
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

/// Registry entry for a theme preset (Light + Dark paired themes).
@immutable
class RisiThemePreset {
  const RisiThemePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.swatchLight,
    required this.swatchAccent,
    required this.swatchDark,
    required this.light,
    required this.dark,
  });

  final String id;
  final String name;
  final String subtitle;
  final Color swatchLight;
  final Color swatchAccent;
  final Color swatchDark;
  final ThemeData light;
  final ThemeData dark;
}

class RisiThemes {
  static const calmMinimalId = 'calm_minimal';
  static const warmPaperId = 'warm_paper';
  static const softSageId = 'soft_sage';
  static const midnightOledId = 'midnight_oled';
  static const sakuraId = 'sakura';

  static final RisiThemePreset calmMinimal = _createPreset(
    id: calmMinimalId,
    name: 'Calm Minimal',
    subtitle: 'Quiet neutral canvas with slate-teal focus',
    lightPrimary: const Color(0xFF2E5458),
    darkPrimary: const Color(0xFF77B2AC),
    lightPalette: const RisiPalette(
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
    ),
    darkPalette: const RisiPalette(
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
    ),
  );

  static final RisiThemePreset warmPaper = _createPreset(
    id: warmPaperId,
    name: 'Warm Paper',
    subtitle: 'Japanese stationery cream & warm ink brown',
    lightPrimary: const Color(0xFF7A4E38),
    darkPrimary: const Color(0xFFD5A58B),
    lightPalette: const RisiPalette(
      canvas: Color(0xFFF7F1E6),
      cellSurface: Color(0xFFFFFCF7),
      cellBorder: Color(0xFFE5DAC8),
      cellEmptySurface: Color(0xFFF0E8DA),
      cellEmptyBorder: Color(0xFFD6C8B2),
      centerSurface: Color(0xFF6E4735),
      centerForeground: Color(0xFFFFFBF4),
      centerBorder: Color(0xFF5A392A),
      doneAccent: Color(0xFF5F7D4E),
      doneTint: Color(0xFFEDF2E7),
      subtleText: Color(0xFF7B6F63),
      divider: Color(0xFFE8DDCC),
      progressTrack: Color(0xFFE5DAC8),
    ),
    darkPalette: const RisiPalette(
      canvas: Color(0xFF171310),
      cellSurface: Color(0xFF221C18),
      cellBorder: Color(0xFF392F28),
      cellEmptySurface: Color(0xFF1C1714),
      cellEmptyBorder: Color(0xFF322923),
      centerSurface: Color(0xFF4A3125),
      centerForeground: Color(0xFFFAF0E8),
      centerBorder: Color(0xFF8C624D),
      doneAccent: Color(0xFF8DB077),
      doneTint: Color(0xFF232C1E),
      subtleText: Color(0xFFA8998D),
      divider: Color(0xFF2D251F),
      progressTrack: Color(0xFF342B25),
    ),
  );

  static final RisiThemePreset softSage = _createPreset(
    id: softSageId,
    name: 'Soft Sage',
    subtitle: 'Botanical mist with calm forest accents',
    lightPrimary: const Color(0xFF3B6350),
    darkPrimary: const Color(0xFF8DC0A5),
    lightPalette: const RisiPalette(
      canvas: Color(0xFFF1F5F2),
      cellSurface: Color(0xFFFFFFFF),
      cellBorder: Color(0xFFD9E3DC),
      cellEmptySurface: Color(0xFFE9EFEA),
      cellEmptyBorder: Color(0xFFC8D5CC),
      centerSurface: Color(0xFF3B6350),
      centerForeground: Color(0xFFF7FBF8),
      centerBorder: Color(0xFF2F5040),
      doneAccent: Color(0xFF2F7D5B),
      doneTint: Color(0xFFE5F2EB),
      subtleText: Color(0xFF627269),
      divider: Color(0xFFDFE7E1),
      progressTrack: Color(0xFFDCE5DE),
    ),
    darkPalette: const RisiPalette(
      canvas: Color(0xFF101613),
      cellSurface: Color(0xFF18211C),
      cellBorder: Color(0xFF2A3931),
      cellEmptySurface: Color(0xFF141B17),
      cellEmptyBorder: Color(0xFF25322B),
      centerSurface: Color(0xFF243F32),
      centerForeground: Color(0xFFEAF5EE),
      centerBorder: Color(0xFF4F826A),
      doneAccent: Color(0xFF72C29B),
      doneTint: Color(0xFF1A2E24),
      subtleText: Color(0xFF90A398),
      divider: Color(0xFF222E27),
      progressTrack: Color(0xFF27352E),
    ),
  );

  static final RisiThemePreset midnightOled = _createPreset(
    id: midnightOledId,
    name: 'Midnight OLED',
    subtitle: 'True black dark mode & crisp monochrome light',
    lightPrimary: const Color(0xFF22262C),
    darkPrimary: const Color(0xFFBAC4D0),
    lightPalette: const RisiPalette(
      canvas: Color(0xFFF4F5F7),
      cellSurface: Color(0xFFFFFFFF),
      cellBorder: Color(0xFFE1E4E8),
      cellEmptySurface: Color(0xFFEBEDF0),
      cellEmptyBorder: Color(0xFFD0D5DC),
      centerSurface: Color(0xFF1E2228),
      centerForeground: Color(0xFFFFFFFF),
      centerBorder: Color(0xFF14171B),
      doneAccent: Color(0xFF2F7D62),
      doneTint: Color(0xFFE8F3EE),
      subtleText: Color(0xFF636B75),
      divider: Color(0xFFE3E6EB),
      progressTrack: Color(0xFFDFE3E8),
    ),
    darkPalette: const RisiPalette(
      canvas: Color(0xFF000000),
      cellSurface: Color(0xFF0E1013),
      cellBorder: Color(0xFF242830),
      cellEmptySurface: Color(0xFF07080A),
      cellEmptyBorder: Color(0xFF1E2229),
      centerSurface: Color(0xFF181C22),
      centerForeground: Color(0xFFF4F6F9),
      centerBorder: Color(0xFF566070),
      doneAccent: Color(0xFF68BE9B),
      doneTint: Color(0xFF102019),
      subtleText: Color(0xFF8C949F),
      divider: Color(0xFF1C2026),
      progressTrack: Color(0xFF1E2229),
    ),
  );

  static final RisiThemePreset sakura = _createPreset(
    id: sakuraId,
    name: 'Sakura Blossom',
    subtitle: 'Japanese cherry blossom with drifting petals',
    lightPrimary: const Color(0xFF9E4B64),
    darkPrimary: const Color(0xFFE3A0B4),
    lightPalette: const RisiPalette(
      canvas: Color(0xFFFDF6F7),
      cellSurface: Color(0xFFFFFFFF),
      cellBorder: Color(0xFFEED4D9),
      cellEmptySurface: Color(0xFFF8ECEF),
      cellEmptyBorder: Color(0xFFE4C5CC),
      centerSurface: Color(0xFF9E4B64),
      centerForeground: Color(0xFFFFF8F9),
      centerBorder: Color(0xFF833A50),
      doneAccent: Color(0xFF4E7A5D),
      doneTint: Color(0xFFECF4EE),
      subtleText: Color(0xFF7D676D),
      divider: Color(0xFFF1DCE0),
      progressTrack: Color(0xFFF0D9DE),
    ),
    darkPalette: const RisiPalette(
      canvas: Color(0xFF151114),
      cellSurface: Color(0xFF20191E),
      cellBorder: Color(0xFF3A2B35),
      cellEmptySurface: Color(0xFF1A1418),
      cellEmptyBorder: Color(0xFF31252D),
      centerSurface: Color(0xFF4F2937),
      centerForeground: Color(0xFFFDF0F3),
      centerBorder: Color(0xFFC97A92),
      doneAccent: Color(0xFF84B996),
      doneTint: Color(0xFF1D2C22),
      subtleText: Color(0xFFA8939B),
      divider: Color(0xFF2D2129),
      progressTrack: Color(0xFF33262E),
    ),
  );

  static final List<RisiThemePreset> presets = [
    calmMinimal,
    warmPaper,
    softSage,
    midnightOled,
    sakura,
  ];

  static RisiThemePreset byId(String id) {
    return presets.firstWhere((p) => p.id == id, orElse: () => calmMinimal);
  }

  static RisiThemePreset _createPreset({
    required String id,
    required String name,
    required String subtitle,
    required Color lightPrimary,
    required Color darkPrimary,
    required RisiPalette lightPalette,
    required RisiPalette darkPalette,
  }) {
    return RisiThemePreset(
      id: id,
      name: name,
      subtitle: subtitle,
      swatchLight: lightPalette.canvas,
      swatchAccent: lightPrimary,
      swatchDark: darkPalette.canvas,
      light: _buildTheme(
        brightness: Brightness.light,
        primary: lightPrimary,
        onPrimary: Colors.white,
        onSurface: const Color(0xFF1F2322),
        error: const Color(0xFFB33A3A),
        palette: lightPalette,
      ),
      dark: _buildTheme(
        brightness: Brightness.dark,
        primary: darkPrimary,
        onPrimary: const Color(0xFF111417),
        onSurface: const Color(0xFFECEFED),
        error: const Color(0xFFE06C6C),
        palette: darkPalette,
      ),
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color onSurface,
    required Color error,
    required RisiPalette palette,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      surface: palette.canvas,
    ).copyWith(
      primary: primary,
      onPrimary: onPrimary,
      surface: palette.cellSurface,
      onSurface: onSurface,
      outline: palette.cellBorder,
      error: error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.canvas,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: onSurface,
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
          borderSide: BorderSide(color: primary, width: 1.6),
        ),
      ),
      dividerColor: palette.divider,
    );
  }
}

extension RisiThemeContext on BuildContext {
  RisiPalette get risi => Theme.of(this).extension<RisiPalette>()!;
}
