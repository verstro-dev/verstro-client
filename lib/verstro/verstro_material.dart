import 'package:flutter/material.dart';
import 'package:prism_ui/shape.dart' show AppShape;
import 'package:prism_ui/surface.dart' show SurfaceLevel;
import 'package:prism_ui/theme_data.dart' as prism;

class VerstroMaterial extends StatelessWidget {
  const VerstroMaterial({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = prism.Theme.of(context);
    final scheme = theme.colorScheme;
    return Theme(
      data: ThemeData(
        platform: theme.platform,
        fontFamily: theme.fontFamily,
        fontFamilyFallback: theme.fontFamilyFallback,
        scaffoldBackgroundColor: theme.scaffoldBackgroundColor,
        cardTheme: CardThemeData(
          color: SurfaceLevel.card.colorOf(scheme),
          elevation: 0,
          shape: AppShape.lg,
        ),
        colorScheme: ColorScheme(
          brightness: scheme.brightness,
          primary: scheme.primary,
          onPrimary: scheme.onPrimary,
          primaryContainer: scheme.primaryContainer,
          onPrimaryContainer: scheme.onPrimaryContainer,
          secondary: scheme.secondary,
          onSecondary: scheme.onSecondary,
          secondaryContainer: scheme.secondaryContainer,
          onSecondaryContainer: scheme.onSecondaryContainer,
          tertiary: scheme.tertiary,
          onTertiary: scheme.onTertiary,
          tertiaryContainer: scheme.tertiaryContainer,
          onTertiaryContainer: scheme.onTertiaryContainer,
          error: scheme.error,
          onError: scheme.onError,
          errorContainer: scheme.errorContainer,
          onErrorContainer: scheme.onErrorContainer,
          surface: scheme.surface,
          onSurface: scheme.onSurface,
          surfaceContainerLowest: scheme.surfaceContainerLowest,
          surfaceContainerLow: scheme.surfaceContainerLow,
          surfaceContainer: scheme.surfaceContainer,
          surfaceContainerHigh: scheme.surfaceContainerHigh,
          surfaceContainerHighest: scheme.surfaceContainerHighest,
          onSurfaceVariant: scheme.onSurfaceVariant,
          outline: scheme.outline,
          outlineVariant: scheme.outlineVariant,
          inverseSurface: scheme.inverseSurface,
          onInverseSurface: scheme.onInverseSurface,
          inversePrimary: scheme.inversePrimary,
          surfaceTint: scheme.surfaceTint,
          shadow: scheme.shadow,
          scrim: scheme.scrim,
        ),
        useMaterial3: true,
      ),
      child: ScaffoldMessenger(child: child),
    );
  }
}
