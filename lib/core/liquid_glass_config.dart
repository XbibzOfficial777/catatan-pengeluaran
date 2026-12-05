/// Liquid Glass configuration — port of `defaults.ts` from
/// https://github.com/ybouane/liquidglass (`@ybouane/liquidglass` v1.0.3).
///
/// The web library renders glass with WebGL shaders (`shaders.ts`):
/// rounded-rect SDF, biconvex bevel height field, dual-surface
/// refraction, chromatic aberration, edge-weighted blur mix, Fresnel,
/// multi-light Blinn-Phong specular, inner-stroke rim and drop shadow.
/// Flutter has no `html-to-image` capture / WebGL texture pipeline, so
/// this Dart config keeps the *same* parameter names, ranges and
/// defaults, and `LiquidGlass` (widgets/liquid_glass.dart) implements
/// the same math with `BackdropFilter` (native backdrop blur, the
/// Flutter equivalent of the shader's `u_blurTex`) plus a custom
/// painter for bevel / fresnel / specular / chromatic fringe.
/// See `docs/LIQUID_GLASS.md` for the full mapping table and
/// `assets/shaders/liquid_glass.frag` for the GLSL port.
class LiquidGlassConfig {
  const LiquidGlassConfig({
    this.blurAmount = 0.0,
    this.refraction = 0.69,
    this.chromAberration = 0.05,
    this.edgeHighlight = 0.05,
    this.specular = 0.0,
    this.fresnel = 1.0,
    this.distortion = 0.0,
    this.cornerRadius = 65,
    this.zRadius = 40,
    this.opacity = 1.0,
    this.saturation = 0.0,
    this.tintStrength = 0.0,
    this.brightness = 0.0,
    this.shadowOpacity = 0.30,
    this.shadowSpread = 10,
    this.shadowOffsetY = 1,
    this.floating = false,
    this.button = false,
    this.bevelMode = 0,
    this.useBackdropBlur = true,
  });

  /// Background blur strength (0 = sharp, 1 = maximum blur).
  /// Web: Gaussian blur passes over `u_blurTex`. Flutter: sigma = blur * 12.
  final double blurAmount;

  /// How much the glass bends the image behind it.
  final double refraction;

  /// Chromatic aberration / colour fringing at edges.
  final double chromAberration;

  /// Edge glow / rim lighting intensity.
  final double edgeHighlight;

  /// Specular highlight intensity (multi-light Blinn-Phong).
  final double specular;

  /// Fresnel reflection at grazing angles.
  final double fresnel;

  /// Micro-distortion noise strength.
  final double distortion;

  /// Corner radius in CSS pixels (logical px in Flutter).
  final double cornerRadius;

  /// Bevel depth — curvature of the pill cross-section.
  final double zRadius;

  /// Overall glass panel opacity.
  final double opacity;

  /// Saturation adjustment (-1 grayscale, 0 normal, 1 vivid).
  final double saturation;

  /// Cool blue glass tint strength.
  final double tintStrength;

  /// Brightness adjustment (-0.5 to 0.5).
  final double brightness;

  /// Drop shadow opacity (0 = none, 1 = full black).
  final double shadowOpacity;

  /// Drop shadow spread in px.
  final double shadowSpread;

  /// Shadow vertical offset in px.
  final double shadowOffsetY;

  /// Drag-to-move via pointer events (web `floating: true`).
  final bool floating;

  /// Button mode — hover brightens, press flattens bevel + deepens shadow.
  final bool button;

  /// 0 = biconvex pill (default), 1 = dome / plano-convex magnifier.
  /// Pair mode 1 with `cornerRadius == zRadius` for a half-sphere.
  final int bevelMode;

  /// Pakai BackdropFilter blur asli. MATIKAN untuk kartu di dalam
  /// ListView scroll (tile pengeluaran/hutang, metric, akun, dll):
  /// BackdropFilter per kartu sangat berat di Android low-end dan
  /// membuat scroll patah-patah. Kartu ringan tetap bening lewat
  /// tint translusen + painter bevel, tanpa blur backdrop.
  /// Blur hanya untuk chrome melayang: AppBar, bottom bar, FAB,
  /// dan kartu hero (Uang Saku / Total Pengeluaran).
  final bool useBackdropBlur;

  /// Exact defaults from `defaults.ts` (`DEFAULTS`).
  static const defaults = LiquidGlassConfig();

  LiquidGlassConfig copyWith({
    double? blurAmount,
    double? refraction,
    double? chromAberration,
    double? edgeHighlight,
    double? specular,
    double? fresnel,
    double? distortion,
    double? cornerRadius,
    double? zRadius,
    double? opacity,
    double? saturation,
    double? tintStrength,
    double? brightness,
    double? shadowOpacity,
    double? shadowSpread,
    double? shadowOffsetY,
    bool? floating,
    bool? button,
    int? bevelMode,
    bool? useBackdropBlur,
  }) {
    return LiquidGlassConfig(
      blurAmount: blurAmount ?? this.blurAmount,
      refraction: refraction ?? this.refraction,
      chromAberration: chromAberration ?? this.chromAberration,
      edgeHighlight: edgeHighlight ?? this.edgeHighlight,
      specular: specular ?? this.specular,
      fresnel: fresnel ?? this.fresnel,
      distortion: distortion ?? this.distortion,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      zRadius: zRadius ?? this.zRadius,
      opacity: opacity ?? this.opacity,
      saturation: saturation ?? this.saturation,
      tintStrength: tintStrength ?? this.tintStrength,
      brightness: brightness ?? this.brightness,
      shadowOpacity: shadowOpacity ?? this.shadowOpacity,
      shadowSpread: shadowSpread ?? this.shadowSpread,
      shadowOffsetY: shadowOffsetY ?? this.shadowOffsetY,
      floating: floating ?? this.floating,
      button: button ?? this.button,
      bevelMode: bevelMode ?? this.bevelMode,
      useBackdropBlur: useBackdropBlur ?? this.useBackdropBlur,
    );
  }

  // ── Presets (from site/index.html demo configs) ──────────────────

  /// Bening / clear — the requested look. Based on the demo's
  /// "Frosted" preview (`blurAmount: 0.25, cornerRadius: 30,
  /// floating: true`) with specular/edge boosted so the bevel reads
  /// on a light warm-cream canvas, and a soft shadow.
  static const clear = LiquidGlassConfig(
    blurAmount: 0.28,
    refraction: 0.69,
    chromAberration: 0.05,
    edgeHighlight: 0.22,
    specular: 0.35,
    fresnel: 1.0,
    cornerRadius: 24,
    zRadius: 18,
    opacity: 1.0,
    tintStrength: 0.06,
    brightness: 0.02,
    shadowOpacity: 0.16,
    shadowSpread: 14,
    shadowOffsetY: 6,
  );

  /// Bening ringan — untuk kartu di dalam list scroll. Sama beningnya
  /// secara visual (tint + bevel + specular), tapi TANPA BackdropFilter
  /// sehingga scroll tetap 60fps di HP low-end. Ini preset default
  /// untuk LiquidGlassCard di tile/list.
  static const clearLight = LiquidGlassConfig(
    blurAmount: 0.12,
    refraction: 0.69,
    chromAberration: 0.04,
    edgeHighlight: 0.18,
    specular: 0.22,
    fresnel: 1.0,
    cornerRadius: 20,
    zRadius: 14,
    opacity: 1.0,
    tintStrength: 0.05,
    brightness: 0.01,
    shadowOpacity: 0.10,
    shadowSpread: 8,
    shadowOffsetY: 3,
    useBackdropBlur: false,
  );

  /// Frosted — stronger blur, softer edges.
  static const frosted = LiquidGlassConfig(
    blurAmount: 0.45,
    refraction: 0.69,
    chromAberration: 0.05,
    edgeHighlight: 0.18,
    specular: 0.25,
    fresnel: 1.0,
    cornerRadius: 28,
    zRadius: 20,
    tintStrength: 0.08,
    shadowOpacity: 0.14,
    shadowSpread: 16,
    shadowOffsetY: 6,
  );

  /// Dark — demo preview-dark (`brightness: -0.3, blurAmount: 0.25,
  /// cornerRadius: 50`).
  static const dark = LiquidGlassConfig(
    blurAmount: 0.25,
    refraction: 0.69,
    chromAberration: 0.05,
    edgeHighlight: 0.20,
    specular: 0.30,
    fresnel: 1.0,
    cornerRadius: 28,
    zRadius: 20,
    brightness: -0.18,
    tintStrength: 0.10,
    shadowOpacity: 0.28,
    shadowSpread: 16,
    shadowOffsetY: 8,
  );

  /// Button — demo glass-btn (`button: true, cornerRadius: 28,
  /// blurAmount: 0.3, brightness: -0.1`).
  static const buttonPreset = LiquidGlassConfig(
    blurAmount: 0.30,
    refraction: 0.69,
    chromAberration: 0.05,
    edgeHighlight: 0.25,
    specular: 0.40,
    fresnel: 1.0,
    cornerRadius: 28,
    zRadius: 20,
    brightness: -0.05,
    shadowOpacity: 0.20,
    shadowSpread: 12,
    shadowOffsetY: 4,
    button: true,
  );

  /// Magnifier dome — demo (`bevelMode: 1, cornerRadius: 30,
  /// zRadius: 30, blurAmount: 0, refraction: 1.2, edgeHighlight: 0.15,
  /// shadowOpacity: 0.2`).
  static const magnifier = LiquidGlassConfig(
    blurAmount: 0.0,
    refraction: 1.2,
    chromAberration: 0.05,
    edgeHighlight: 0.15,
    specular: 0.45,
    fresnel: 1.0,
    cornerRadius: 30,
    zRadius: 30,
    shadowOpacity: 0.20,
    shadowSpread: 10,
    shadowOffsetY: 3,
    bevelMode: 1,
  );

  /// Pill — tab indicator / bottom bar (`cornerRadius: 16, zRadius: 16,
  /// blurAmount: 0, edgeHighlight: 0.2, shadowOpacity: 0.25` from demo).
  static const pill = LiquidGlassConfig(
    blurAmount: 0.22,
    refraction: 0.69,
    chromAberration: 0.04,
    edgeHighlight: 0.20,
    specular: 0.35,
    fresnel: 1.0,
    cornerRadius: 999,
    zRadius: 16,
    shadowOpacity: 0.18,
    shadowSpread: 12,
    shadowOffsetY: 5,
  );
}
