import 'package:material_ui/material_ui.dart';

class StudioColors {
  final bool dark;
  const StudioColors(this.dark);
  factory StudioColors.of(BuildContext context) =>
      StudioColors(Theme.of(context).brightness == Brightness.dark);

  Color get background =>
      dark ? const Color(0xff0a0a0f) : const Color(0xfff6f6fb);
  Color get surface => dark ? const Color(0xff111118) : Colors.white;
  Color get card => dark ? const Color(0xff1e1e28) : Colors.white;
  Color get elevated =>
      dark ? const Color(0xff18181f) : const Color(0xfff0f0f7);
  Color get border => dark ? const Color(0xff30303d) : const Color(0xffe1e1ea);
  Color get text => dark ? const Color(0xfff1f1f8) : const Color(0xff17171f);
  Color get secondary =>
      dark ? const Color(0xff9898b0) : const Color(0xff55556b);
  Color get accent => dark ? const Color(0xffa78bfa) : const Color(0xff6d28d9);
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xff7c3aed), Color(0xff4f46e5)],
  );

  BoxDecoration panel({double radius = 20}) => BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: border),
    boxShadow: [
      if (!dark)
        const BoxShadow(
          color: Color(0x0f1e1e3c),
          blurRadius: 20,
          offset: Offset(0, 4),
        ),
    ],
  );
}

class BrandMark extends StatelessWidget {
  final bool compact;
  const BrandMark({super.key, this.compact = false});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: compact ? 30 : 36,
        height: compact ? 30 : 36,
        decoration: BoxDecoration(
          gradient: StudioColors.gradient,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.movie_creation_outlined,
          color: Colors.white,
          size: 21,
        ),
      ),
      const SizedBox(width: 10),
      const GradientLabel('AutoShorts', size: 19),
    ],
  );
}

class GradientLabel extends StatelessWidget {
  final String text;
  final double size;
  const GradientLabel(this.text, {super.key, required this.size});
  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: colors.dark
            ? const [Color(0xffa78bfa), Color(0xff60a5fa)]
            : const [Color(0xff7c3aed), Color(0xff4338ca)],
      ).createShader(bounds),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: size,
          height: 1.12,
          fontWeight: FontWeight.w800,
          letterSpacing: -size * .025,
        ),
      ),
    );
  }
}

class BrandButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  const BrandButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
  });
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? .55 : 1,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            gradient: StudioColors.gradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x407c3aed),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, color: Colors.white, size: 18),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

ThemeData studioTheme(Brightness brightness) {
  final colors = StudioColors(brightness == Brightness.dark);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff7c3aed),
        brightness: brightness,
      ).copyWith(
        primary: colors.accent,
        secondary: const Color(0xff4f46e5),
        surface: colors.card,
        onSurface: colors.text,
        onSurfaceVariant: colors.secondary,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    fontFamily: 'Inter',
    cardTheme: CardThemeData(
      color: colors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.elevated,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.border),
      ),
    ),
  );
}
