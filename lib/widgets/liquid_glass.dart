/// Liquid Glass widgets for Flutter — port of `@ybouane/liquidglass`
/// (https://github.com/ybouane/liquidglass) to Flutter.
///
/// Web pipeline (README "How It Works"):
///   1. Non-glass children are rasterised with `html-to-image`.
///   2. Glass elements get an injected `<canvas>` with WebGL output.
///   3. Per panel: crop scene → Gaussian blur → fragment shader
///      (refraction, chromatic aberration, Fresnel, multi-light
///      specular, inner-stroke rim, drop shadow).
///   4. Layered compositing so upper glass sees lower glass.
///
/// Flutter equivalent used here:
///   1. `BackdropFilter` + `ImageFilter.blur` = the shader's blurred
///      texture (`u_blurTex`, `blurAmount` → sigma).
///   2. Translucent tint layer = shader tint / brightness / saturation.
///   3. `_LiquidGlassPainter` = the fragment shader's bevel height
///      field, Fresnel rim, specular lights (L1..L4), inner stroke
///      with top bias, chromatic fringe and edge highlight.
///   4. `BoxShadow` = shader drop shadow (`shadowOpacity/Spread/OffsetY`).
///
/// Glass therefore needs a *vibrant background behind it* to refract
/// (same rule as the web lib: "the root itself is never captured —
/// put backgrounds in a sibling inside the root"). Use
/// [LiquidGlassBackground] behind the scaffold so blur/refraction
/// are visible. See docs/LIQUID_GLASS.md.
library;

import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/liquid_glass_config.dart';
import '../core/palette.dart';

/// A single liquid-glass panel. Equivalent of one glass element in
/// `LiquidGlass.init({ root, glassElements })` — wrap any content.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.config = LiquidGlassConfig.clear,
    this.padding = const EdgeInsets.all(16),
    this.tint,
    this.onTap,
  });

  final Widget child;
  final LiquidGlassConfig config;
  final EdgeInsetsGeometry padding;

  /// Optional tint override (defaults to a cool white tint, like the
  /// shader's `col * vec3(0.92, 0.95, 1.05)` at `tintStrength`).
  final Color? tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final sigma = config.useBackdropBlur ? config.blurAmount * 12.0 : 0.0;
    final baseTint = tint ??
        (isDark ? const Color(0xFF2A2A32) : const Color(0xFFFFFFFF));
    // Bening: mostly transparent so backdrop shows through, with a
    // faint cool tint (shader: mix(col, col*vec3(.92,.95,1.05), tint)).
    final fillAlpha = (isDark ? 0.34 : 0.30) * config.opacity;
    final fill = baseTint.withValues(
      alpha: (fillAlpha + config.tintStrength * 0.10).clamp(0.0, 0.85),
    );

    final panel = RepaintBoundary(
      child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(config.cornerRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: config.shadowOpacity),
            blurRadius: config.shadowSpread * 1.6,
            spreadRadius: config.shadowSpread * 0.15,
            offset: Offset(0, config.shadowOffsetY),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(config.cornerRadius),
        child: Stack(
          children: [
            // 1) Backdrop blur — shader u_blurTex equivalent.
            // WAJIB Positioned.fill: Container(color) sebagai child
            // non-positioned Stack akan mengembang mengikuti constraint
            // longgar (mis. slot bottomNavigationBar) sehingga panel
            // jadi oval raksasa setinggi layar (bug v1.6.0).
            // Hanya Padding(child) yang boleh menentukan ukuran Stack.
            Positioned.fill(
              child: sigma > 0.5
                  ? BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: sigma,
                        sigmaY: sigma,
                      ),
                      child: Container(color: fill),
                    )
                  : Container(color: fill),
            ),
            // 2) Bevel / fresnel / specular / chromatic painter.
            Positioned.fill(
              child: CustomPaint(
                painter: _LiquidGlassPainter(config: config, isDark: isDark),
              ),
            ),
            // 3) Content — satu-satunya penentu ukuran panel.
            Padding(padding: padding, child: child),
          ],
        ),
      ),
      ),
    );

    if (onTap == null) return panel;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(config.cornerRadius),
        child: panel,
      ),
    );
  }
}

/// Card-shaped liquid glass (replaces solid `Card` / white containers).
class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({
    super.key,
    required this.child,
    this.config = LiquidGlassConfig.clearLight,
    this.padding = const EdgeInsets.all(16),
    this.tint,
    this.onTap,
    this.enableBlur = false,
  });

  final Widget child;
  final LiquidGlassConfig config;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final VoidCallback? onTap;

  /// Blur backdrop asli hanya untuk kartu hero (sedikit, di atas).
  /// Kartu di list scroll biarkan false agar ringan.
  final bool enableBlur;

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      config: enableBlur
          ? config.copyWith(useBackdropBlur: true)
          : config.copyWith(useBackdropBlur: false),
      padding: padding,
      tint: tint,
      onTap: onTap,
      child: child,
    );
  }
}

/// Liquid-glass button — web `button: true` mode: hover brightens
/// (+0.2 brightness), press flattens bevel (`zRadius * 0.8`) and
/// deepens shadow (`shadowSpread * 1.2`), mirroring
/// `LiquidGlass._getConfig` button handling.
class LiquidGlassButton extends StatefulWidget {
  const LiquidGlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.config = LiquidGlassConfig.buttonPreset,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
    this.tint,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final LiquidGlassConfig config;
  final EdgeInsetsGeometry padding;
  final Color? tint;

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    var cfg = widget.config;
    if (_pressed) {
      cfg = cfg.copyWith(
        zRadius: cfg.zRadius * 0.8,
        shadowSpread: cfg.shadowSpread * 1.2,
      );
    } else if (_hover) {
      cfg = cfg.copyWith(brightness: cfg.brightness + 0.2);
    }
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: LiquidGlass(
            config: cfg,
            padding: widget.padding,
            tint: widget.tint,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Floating (draggable) liquid glass — web `floating: true`.
/// Drag with pointer; position is a translate offset, constrained
/// loosely to the parent (web lib constrains to root bounds).
class LiquidGlassFloating extends StatefulWidget {
  const LiquidGlassFloating({
    super.key,
    required this.child,
    this.config = LiquidGlassConfig.clear,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final LiquidGlassConfig config;
  final EdgeInsetsGeometry padding;

  @override
  State<LiquidGlassFloating> createState() => _LiquidGlassFloatingState();
}

class _LiquidGlassFloatingState extends State<LiquidGlassFloating> {
  Offset _offset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (d) => setState(() => _offset += d.delta),
      child: Transform.translate(
        offset: _offset,
        child: LiquidGlass(
          config: widget.config.copyWith(floating: true),
          padding: widget.padding,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Ambient background that makes liquid glass visible: warm gradient
/// canvas + soft blurred colour blobs (orange / mint / sky), the
/// Flutter equivalent of the web demo's background images that the
/// shader refracts. Without a vibrant backdrop, clear glass looks
/// like plain translucent white.
class LiquidGlassBackground extends StatelessWidget {
  const LiquidGlassBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? canvasDark : canvasLight;
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF1E1D18), base, const Color(0xFF2B241C)]
                  : [const Color(0xFFFFF3E8), base, const Color(0xFFEAF3EE)],
            ),
          ),
        ),
        // Soft blobs — radial gradients (no hard edges).
        Positioned(
          top: -90,
          right: -70,
          child: _Blob(
            size: 260,
            color: cursorOrange.withValues(alpha: isDark ? 0.30 : 0.38),
          ),
        ),
        Positioned(
          top: 180,
          left: -110,
          child: _Blob(
            size: 240,
            color: semanticMint.withValues(alpha: isDark ? 0.22 : 0.30),
          ),
        ),
        Positioned(
          bottom: -80,
          right: -60,
          child: _Blob(
            size: 280,
            color: const Color(0xFF38BDF8).withValues(
              alpha: isDark ? 0.18 : 0.26,
            ),
          ),
        ),
        Positioned(
          bottom: 140,
          left: -50,
          child: _Blob(
            size: 170,
            color: const Color(0xFFFACC15).withValues(
              alpha: isDark ? 0.12 : 0.20,
            ),
          ),
        ),
        if (child != null) child!,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

/// Floating liquid-glass bottom bar (iOS-style tab bar), replacing
/// the solid `NavigationBar`. Selected destination gets a glass
/// pill indicator, like the demo's `#glass-tab-indicator`.
class LiquidGlassBottomBar extends StatefulWidget {
  const LiquidGlassBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;

  @override
  State<LiquidGlassBottomBar> createState() => _LiquidGlassBottomBarState();
}

class _LiquidGlassBottomBarState extends State<LiquidGlassBottomBar> {
  double _dragAccum = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Bisa digeser: swipe kiri/kanan pada bar untuk pindah tab
    // (seperti referensi tab indicator yang bisa digeser), selain tap.
    // Pakai akumulasi delta drag (bukan hanya velocity di akhir) agar
    // geseran pelan maupun fling sama-sama terdeteksi.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (details) {
        _dragAccum += details.delta.dx;
        if (_dragAccum < -56 && widget.selectedIndex < widget.destinations.length - 1) {
          widget.onDestinationSelected(widget.selectedIndex + 1);
          _dragAccum = 0;
        } else if (_dragAccum > 56 && widget.selectedIndex > 0) {
          widget.onDestinationSelected(widget.selectedIndex - 1);
          _dragAccum = 0;
        }
      },
      onHorizontalDragEnd: (_) => _dragAccum = 0,
      onHorizontalDragCancel: () => _dragAccum = 0,
      child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
        child: SizedBox(
          height: 72,
          child: LiquidGlass(
          config: LiquidGlassConfig.pill,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            children: [
              for (var i = 0; i < widget.destinations.length; i++)
                Expanded(
                  child: _GlassTab(
                    destination: widget.destinations[i],
                    selected: i == widget.selectedIndex,
                    colors: colors,
                    onTap: () => widget.onDestinationSelected(i),
                  ),
                ),
            ],
          ),
          ),
        ),
      ),
      ),
    );
  }
}

class _GlassTab extends StatelessWidget {
  const _GlassTab({
    required this.destination,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final NavigationDestination destination;
  final bool selected;
  final ColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = selected
        ? (destination.selectedIcon ?? destination.icon)
        : destination.icon;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: selected
              ? colors.primary.withValues(alpha: 0.16)
              : Colors.transparent,
          border: Border.all(
            color: selected
                ? Colors.white.withValues(alpha: 0.45)
                : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(height: 2),
            Text(
              destination.label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating liquid-glass app bar pill.
class LiquidGlassAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const LiquidGlassAppBar({
    super.key,
    required this.title,
    this.actions = const [],
  });

  final Widget title;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
        child: LiquidGlass(
          config: LiquidGlassConfig.pill.copyWith(cornerRadius: 22),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            children: [
              Expanded(child: title),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

// ── Painter: shader math in Dart ────────────────────────────────────

/// Implements the fragment shader's bevel / fresnel / specular /
/// inner-stroke / chromatic-fringe math as 2D painting.
///
/// Shader references (`shaders.ts` FS_GLASS):
/// - `rrSDF` rounded-rect signed distance → RRect strokes.
/// - `bevelHeight(d, zR) = sqrt(d*(2*zR-d))` → edge band width ~ zRadius.
/// - `edge = smoothstep(maxD*0.35, 0, inside)` → rim highlight.
/// - `innerStroke` with `topBias = 0.5 + 0.5*(-localPx.y/half.y)`.
/// - Specular: L1(0.4,0.7,1) pow90, L2(-0.3,-0.5,1) pow50*0.3,
///   L3(0.1,0.3,1) pow6*0.1, L4(0,0.9,0.4) pow120*0.6.
/// - Fresnel: `pow(1-|N.z|, 4) * fresnel` → rim alpha.
/// - Chromatic aberration: R/B offset along normal at edges.
class _LiquidGlassPainter extends CustomPainter {
  _LiquidGlassPainter({required this.config, required this.isDark});

  final LiquidGlassConfig config;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final radius = config.cornerRadius.clamp(0.0, math.min(size.width, size.height) / 2);
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    // ── Edge highlight band (rim) ──
    // Shader: rim = edge * edgeHighlight * 0.22, innerGlow similar.
    if (config.edgeHighlight > 0) {
      final rimAlpha = (config.edgeHighlight * 0.55).clamp(0.0, 0.6);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: rimAlpha);
      canvas.drawRRect(rrect.deflate(0.7), paint);
    }

    // ── Inner stroke with top bias ──
    // Shader: innerStroke *= (0.4 + 0.6 * topBias), topBias from -y.
    {
      final topPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(
          alpha: (0.35 + config.edgeHighlight * 0.9).clamp(0.0, 0.75),
        );
      // Top edge only: draw an arc-ish line across the top inset.
      final inset = 1.2;
      final topRect = Rect.fromLTWH(
        inset + radius * 0.4,
        inset,
        size.width - inset * 2 - radius * 0.8,
        1,
      );
      canvas.drawRect(topRect, topPaint);
      // Full inner stroke, fainter.
      final strokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.18);
      canvas.drawRRect(rrect.deflate(1.2), strokePaint);
    }

    // ── Chromatic aberration fringe ──
    // Shader samples R/B with ±caD along the surface normal at edges.
    if (config.chromAberration > 0) {
      final ca = (config.chromAberration * 2.2).clamp(0.0, 0.5);
      final red = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFFFF3B30).withValues(alpha: ca);
      final blue = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFF0A84FF).withValues(alpha: ca);
      canvas.drawRRect(
        rrect.deflate(0.4).shift(const Offset(0.6, 0)),
        red,
      );
      canvas.drawRRect(
        rrect.deflate(0.4).shift(const Offset(-0.6, 0)),
        blue,
      );
    }

    // ── Fresnel rim ──
    // Shader: fres = pow(1-|N.z|,4)*fresnel; mix(fin, white, fres*0.2).
    if (config.fresnel > 0) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = Colors.white.withValues(
          alpha: (config.fresnel * 0.10).clamp(0.0, 0.3),
        );
      canvas.drawRRect(rrect.deflate(1.8), paint);
    }

    // ── Specular highlights (multi-light) ──
    // L1 top-left strong, L4 top-centre sharp, L2 bottom faint.
    if (config.specular > 0) {
      _specular(
        canvas,
        size,
        Offset(size.width * 0.28, size.height * 0.12),
        size.width * 0.55,
        config.specular * 0.28,
      );
      _specular(
        canvas,
        size,
        Offset(size.width * 0.52, size.height * 0.02),
        size.width * 0.30,
        config.specular * 0.18,
      );
      _specular(
        canvas,
        size,
        Offset(size.width * 0.18, size.height * 0.85),
        size.width * 0.40,
        config.specular * 0.07,
      );
    }

    // ── Bevel inner shading (bottom) ──
    // Biconvex pill: light from top, shade at bottom edge.
    // Dome mode (bevelMode 1): stronger centre magnification feel —
    // brighter centre, darker rim.
    final bevelAlpha = config.bevelMode == 1 ? 0.10 : 0.06;
    final bottomGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.white.withValues(alpha: 0.0),
        Colors.black.withValues(alpha: bevelAlpha),
      ],
    );
    canvas.drawRRect(
      rrect,
      Paint()..shader = bottomGrad.createShader(rect),
    );

    if (config.bevelMode == 1) {
      final centre = RadialGradient(
        center: Alignment.center,
        radius: 0.9,
        colors: [
          Colors.white.withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0.0),
        ],
      );
      canvas.drawRRect(
        rrect,
        Paint()..shader = centre.createShader(rect),
      );
    }

    // ── Brightness / tint wash ──
    if (config.brightness != 0 || config.tintStrength > 0) {
      final wash = config.brightness < 0
          ? Colors.black.withValues(alpha: (-config.brightness * 0.5).clamp(0.0, 0.4))
          : Colors.white.withValues(alpha: (config.brightness * 0.5).clamp(0.0, 0.4));
      canvas.drawRRect(rrect, Paint()..color = wash);
      if (config.tintStrength > 0) {
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = const Color(0xFFDCEEFF).withValues(
              alpha: (config.tintStrength * 0.35).clamp(0.0, 0.4),
            ),
        );
      }
    }
  }

  void _specular(
    Canvas canvas,
    Size size,
    Offset centre,
    double radius,
    double alpha,
  ) {
    if (alpha <= 0 || radius <= 0) return;
    final rect = Rect.fromCircle(center: centre, radius: radius);
    final grad = RadialGradient(
      colors: [
        Colors.white.withValues(alpha: alpha.clamp(0.0, 0.5)),
        Colors.white.withValues(alpha: 0),
      ],
    );
    canvas.drawRect(rect, Paint()..shader = grad.createShader(rect));
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassPainter oldDelegate) {
    return oldDelegate.config != config || oldDelegate.isDark != isDark;
  }
}
