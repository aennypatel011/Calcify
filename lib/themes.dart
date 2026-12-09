import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';

enum St { solid, gradient, glass, neu }

const styleNames = {
  St.solid: 'Solid',
  St.gradient: 'Gradient',
  St.glass: 'Glass',
  St.neu: 'Neumorphic',
};

class Pal {
  final String name;
  final St style;
  final bool dark;
  final Color bg1, bg2, key, text, muted, accent, op;
  const Pal(this.name, this.style, this.dark, int a, int b, int c, int d, int e,
      int f, int g)
      : bg1 = Color(a),
        bg2 = Color(b),
        key = Color(c),
        text = Color(d),
        muted = Color(e),
        accent = Color(f),
        op = Color(g);

  Color get hi => Color.lerp(bg1, Colors.white, dark ? 0.07 : 0.8)!;
  Color get lo => Color.lerp(bg1, Colors.black, dark ? 0.5 : 0.2)!;
  Color on(Color c) => ThemeData.estimateBrightnessForColor(c) == Brightness.dark
      ? Colors.white
      : Colors.black;
  Color get sheet => dark
      ? Color.lerp(bg1, bg2, 0.35)!
      : (style == St.neu ? bg1 : Colors.white);
}

// 24 themes: 6 Solid, 6 Gradient, 6 Glass, 6 Neumorphic (dark + light dono).
const pals = <Pal>[
  // ---- Solid ----
  Pal('Classic Black', St.solid, true, 0xFF000000, 0xFF000000, 0xFF222226,
      0xFFFFFFFF, 0xFF8E8E93, 0xFFFF9F0A, 0xFFFF9F0A),
  Pal('Paper White', St.solid, false, 0xFFF2F2F7, 0xFFF2F2F7, 0xFFFFFFFF,
      0xFF111111, 0xFF8A8A8E, 0xFF007AFF, 0xFF007AFF),
  Pal('Emerald', St.solid, true, 0xFF0B1F17, 0xFF0B1F17, 0xFF14352A,
      0xFFE8FFF4, 0xFF7FB59C, 0xFF34D399, 0xFF10B981),
  Pal('Crimson', St.solid, true, 0xFF1A0B0F, 0xFF1A0B0F, 0xFF2C1218,
      0xFFFFEDEE, 0xFFC08A92, 0xFFFF4D5E, 0xFFE11D48),
  Pal('Sky Light', St.solid, false, 0xFFE8F4FF, 0xFFE8F4FF, 0xFFFFFFFF,
      0xFF0B2545, 0xFF5B7394, 0xFF0EA5E9, 0xFF0284C7),
  Pal('Lemon Pop', St.solid, false, 0xFFFFFBE6, 0xFFFFFBE6, 0xFFFFFFFF,
      0xFF3A2E00, 0xFF8F7F3A, 0xFFF59E0B, 0xFFEAB308),
  // ---- Gradient ----
  Pal('Nova Night', St.gradient, true, 0xFF090D1B, 0xFF1B2748, 0xFF1A2742,
      0xFFF3F6FF, 0xFF8490AD, 0xFF54DFFF, 0xFF8C72FF),
  Pal('Sunset Glow', St.gradient, true, 0xFF2A0E26, 0xFF6B1F3F, 0xFF3B1634,
      0xFFFFF1EC, 0xFFC79AA8, 0xFFFF9A5A, 0xFFFF4D79),
  Pal('Forest Mint', St.gradient, true, 0xFF04201A, 0xFF0F4535, 0xFF123A2E,
      0xFFEAFFF6, 0xFF8DBFAA, 0xFF5EEAA8, 0xFF2DD4BF),
  Pal('Royal Gold', St.gradient, true, 0xFF150B33, 0xFF3A1F7A, 0xFF2A1A58,
      0xFFF6F0FF, 0xFFB4A5DB, 0xFFFFC857, 0xFFB388FF),
  Pal('Ocean Breeze', St.gradient, false, 0xFFEAF5FF, 0xFFB9DBFF, 0xFFFFFFFF,
      0xFF0B2545, 0xFF5B7394, 0xFF0077FF, 0xFF00B4D8),
  Pal('Rose Blush', St.gradient, false, 0xFFFFF3F7, 0xFFFFCFE0, 0xFFFFFFFF,
      0xFF4A1230, 0xFF9C6B80, 0xFFE11D74, 0xFFFF7A9C),
  // ---- Glass ----
  Pal('Aurora Glass', St.glass, true, 0xFF0B1B3A, 0xFF4B1D8F, 0xFF1A2742,
      0xFFFFFFFF, 0xFFC3CCF0, 0xFF7DF9FF, 0xFFC792FF),
  Pal('Frost Glass', St.glass, false, 0xFFDDEBFF, 0xFFF3DDFF, 0xFFFFFFFF,
      0xFF1B2A4A, 0xFF5E6C8C, 0xFF3B82F6, 0xFFA855F7),
  Pal('Sunset Glass', St.glass, true, 0xFF3B0A3F, 0xFFD9486B, 0xFF3B1634,
      0xFFFFFFFF, 0xFFF3C6D4, 0xFFFFD166, 0xFFFF5D8F),
  Pal('Ocean Glass', St.glass, true, 0xFF021B3A, 0xFF0B7A8F, 0xFF123A2E,
      0xFFFFFFFF, 0xFFBFE6EE, 0xFF5EEAD4, 0xFF38BDF8),
  Pal('Candy Glass', St.glass, false, 0xFFFFE0F0, 0xFFD9E4FF, 0xFFFFFFFF,
      0xFF3B1D4A, 0xFF86689A, 0xFFEC4899, 0xFF8B5CF6),
  Pal('Emerald Glass', St.glass, true, 0xFF042F2E, 0xFF14532D, 0xFF123A2E,
      0xFFFFFFFF, 0xFFB5E4CF, 0xFF6EE7B7, 0xFFFDE68A),
  // ---- Neumorphic ----
  Pal('Soft Light', St.neu, false, 0xFFE0E5EC, 0xFFE0E5EC, 0xFFE0E5EC,
      0xFF3D4659, 0xFF8B94A7, 0xFF6C63FF, 0xFFFF6584),
  Pal('Soft Dark', St.neu, true, 0xFF2B2F3A, 0xFF2B2F3A, 0xFF2B2F3A,
      0xFFE6E9F2, 0xFF8C93A8, 0xFF7C8CFF, 0xFFFF7AA8),
  Pal('Cream Neu', St.neu, false, 0xFFEFE6DA, 0xFFEFE6DA, 0xFFEFE6DA,
      0xFF4A3B2A, 0xFF9C8B76, 0xFFD97706, 0xFFC2410C),
  Pal('Mint Neu', St.neu, false, 0xFFDCEEE6, 0xFFDCEEE6, 0xFFDCEEE6,
      0xFF1F3D33, 0xFF6F9A89, 0xFF10B981, 0xFF0D9488),
  Pal('Graphite Neu', St.neu, true, 0xFF22252B, 0xFF22252B, 0xFF22252B,
      0xFFECEFF4, 0xFF8B93A1, 0xFF22D3EE, 0xFFA78BFA),
  Pal('Lavender Neu', St.neu, false, 0xFFE6E1F2, 0xFFE6E1F2, 0xFFE6E1F2,
      0xFF3A3358, 0xFF8D86AD, 0xFF7C3AED, 0xFFEC4899),
];

/// Neumorphic shadow. `k` = scale (mini previews ke liye chhota).
List<BoxShadow> neuShadow(Pal p, [double d = 4, double b = 9, double k = 1]) => [
      BoxShadow(color: p.hi, offset: Offset(-d * k, -d * k), blurRadius: b * k),
      BoxShadow(color: p.lo, offset: Offset(d * k, d * k), blurRadius: b * k),
    ];

/// Keys ke beech ka gap: neumorphic me shadow ko jagah chahiye hoti hai,
/// warna padosi key shadow ko kaat deti hai.
double keyGap(Pal p) => p.style == St.neu ? 9 : 5;

/// Poori app ka Material theme isi Pal se banta hai, taaki chips, dropdown,
/// text field, divider, ripple sab theme ke saath badle.
ThemeData themeOf(Pal p) {
  final base = ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: p.dark ? Brightness.dark : Brightness.light);
  final cs = base.copyWith(
    primary: p.accent,
    onPrimary: p.on(p.accent),
    secondary: p.op,
    onSecondary: p.on(p.op),
    surface: p.sheet,
    onSurface: p.text,
    onSurfaceVariant: p.muted,
    outline: p.muted,
    outlineVariant: p.text.withValues(alpha: 0.12),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: p.dark ? Brightness.dark : Brightness.light,
    colorScheme: cs,
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: p.sheet,
    dividerColor: p.text.withValues(alpha: 0.12),
    dividerTheme: DividerThemeData(color: p.text.withValues(alpha: 0.12)),
    splashColor: p.accent.withValues(alpha: 0.12),
    highlightColor: p.accent.withValues(alpha: 0.06),
    textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accent.withValues(alpha: 0.3),
        selectionHandleColor: p.accent),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.accent)),
    chipTheme: ChipThemeData(
      backgroundColor: p.text.withValues(alpha: 0.07),
      selectedColor: p.accent,
      labelStyle: TextStyle(color: p.text, fontWeight: FontWeight.w700),
      secondaryLabelStyle:
          TextStyle(color: p.on(p.accent), fontWeight: FontWeight.w700),
      side: BorderSide.none,
      shape: const StadiumBorder(),
    ),
  );
}

BoxDecoration pageBg(Pal p) => (p.style == St.solid || p.style == St.neu)
    ? BoxDecoration(color: p.bg1)
    : BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [p.bg1, p.bg2]));

BoxDecoration cardDeco(Pal p, [double r = 28]) {
  final br = BorderRadius.circular(r);
  switch (p.style) {
    case St.solid:
      return BoxDecoration(color: p.key, borderRadius: br);
    case St.gradient:
      return BoxDecoration(
          color: p.key.withValues(alpha: p.dark ? 0.55 : 0.85),
          borderRadius: br,
          border: Border.all(color: p.text.withValues(alpha: 0.08)));
    case St.glass:
      return BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: p.dark ? 0.18 : 0.6),
                Colors.white.withValues(alpha: p.dark ? 0.05 : 0.25),
              ]),
          borderRadius: br,
          border: Border.all(
              color: Colors.white.withValues(alpha: p.dark ? 0.3 : 0.75)));
    case St.neu:
      return BoxDecoration(
          color: p.bg1, borderRadius: br, boxShadow: neuShadow(p, 5, 12));
  }
}

/// kind: num / op / util / fn / eq -> (decoration, text color)
(BoxDecoration, Color) keyStyle(Pal p, String kind, {double k = 1}) {
  final br = BorderRadius.circular(22 * (k < 1 ? 0.45 : 1));
  if (kind == 'eq') {
    return (
      BoxDecoration(
        gradient: LinearGradient(colors: [p.accent, p.op]),
        borderRadius: br,
        boxShadow: p.style == St.neu
            ? neuShadow(p, 4, 9, k)
            : [
                BoxShadow(
                    color: p.accent.withValues(alpha: 0.4),
                    blurRadius: 14 * k,
                    offset: Offset(0, 3 * k))
              ],
      ),
      p.on(p.accent)
    );
  }
  final fg = switch (kind) {
    'op' => p.op,
    'util' => p.accent,
    'fn' => p.text.withValues(alpha: 0.85),
    _ => p.text,
  };
  switch (p.style) {
    case St.solid:
      return kind == 'op'
          ? (BoxDecoration(color: p.op, borderRadius: br), p.on(p.op))
          : (BoxDecoration(color: p.key, borderRadius: br), fg);
    case St.gradient:
      return (
        BoxDecoration(
          color: kind == 'op' ? p.op.withValues(alpha: 0.2) : p.key,
          borderRadius: br,
          border: Border.all(color: p.text.withValues(alpha: 0.07)),
        ),
        fg
      );
    case St.glass:
      return (
        BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: kind == 'op'
                  ? [p.op.withValues(alpha: 0.42), p.op.withValues(alpha: 0.16)]
                  : [
                      Colors.white.withValues(alpha: p.dark ? 0.2 : 0.7),
                      Colors.white.withValues(alpha: p.dark ? 0.06 : 0.3),
                    ]),
          borderRadius: br,
          border: Border.all(
              color: Colors.white.withValues(alpha: p.dark ? 0.3 : 0.8)),
        ),
        fg
      );
    case St.neu:
      return (
        BoxDecoration(
            color: p.bg1, borderRadius: br, boxShadow: neuShadow(p, 4, 9, k)),
        fg
      );
  }
}

/// Page background (glass themes me rangeen blobs bhi).
class ThemedBg extends StatelessWidget {
  final Pal p;
  final Widget child;
  const ThemedBg({super.key, required this.p, required this.child});

  Widget _blob(double size, Color c,
      {double? l, double? t, double? r, double? b}) {
    return Positioned(
      left: l,
      top: t,
      right: r,
      bottom: b,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
                colors: [c.withValues(alpha: 0.6), c.withValues(alpha: 0)]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      decoration: pageBg(p),
      child: Stack(children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 400),
              opacity: p.style == St.glass ? 1 : 0,
              child: Stack(children: [
                _blob(300, p.accent, l: -90, t: -60),
                _blob(340, p.op, r: -120, b: 120),
                _blob(220, p.accent, l: 60, b: -60),
              ]),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ]),
    );
  }
}

/// Card (glass me blur ke saath).
class Panel extends StatelessWidget {
  final Pal p;
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  const Panel(
      {super.key,
      required this.p,
      required this.child,
      this.padding = const EdgeInsets.all(18),
      this.radius = 28});

  @override
  Widget build(BuildContext context) {
    final box = AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: padding,
        decoration: cardDeco(p, radius),
        child: child);
    if (p.style != St.glass) return box;
    // Shadow clip ke BAHAR, blur clip ke ANDAR (warna shadow kat jata hai).
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: p.dark ? 0.28 : 0.10),
              blurRadius: 22,
              offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18), child: box),
      ),
    );
  }
}
