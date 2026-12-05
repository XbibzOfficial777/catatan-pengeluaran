# Liquid Glass (Bening) — Port dari @ybouane/liquidglass

Referensi: https://github.com/ybouane/liquidglass (`@ybouane/liquidglass` v1.0.3, MIT)
Target: Flutter `catatan-pengeluaran` (bukan web — library aslinya WebGL/JS).

## Kenapa tidak pakai JS langsung?
Library web memakai WebGL + `html-to-image` untuk me-raster DOM ke texture
(`u_bgTex`/`u_blurTex`), lalu fragment shader `FS_GLASS` (`src/shaders.ts`).
Flutter tidak punya pipeline itu. Port ini mempertahankan **parameter,
default, preset, dan matematika shader yang sama**, diimplementasikan dengan
API Flutter yang setara:

| Web (`defaults.ts` / `shaders.ts`) | Flutter (`liquid_glass_config.dart` / `liquid_glass.dart`) |
|---|---|
| `blurAmount` → Gaussian blur `u_blurTex` (9-tap, 6 pass) | `BackdropFilter` + `ImageFilter.blur(sigma = blurAmount*22)` |
| `refraction` → dual-surface biconvex `hGrad*refrPow*30` | Bevel painter + edge band; shader penuh di `assets/shaders/liquid_glass.frag` |
| `chromAberration` → sample R/B ±`caD` | Fringe R/B offset di painter (`chromAberration*2.2`) |
| `edgeHighlight` → `rim + innerGlow` | Rim stroke putih + inner glow |
| `specular` → multi-light Blinn-Phong L1..L4 | 3 radial specular (L1/L4/L2) |
| `fresnel` → `pow(1-|N.z|,4)` | Rim fresnel stroke |
| `cornerRadius`/`zRadius` → `rrSDF` + `bevelHeight(d,zR)=sqrt(d(2zR-d))` | `RRect` + band bevel ~`zRadius` |
| `tintStrength` → `mix(col, col*vec3(.92,.95,1.05), tint)` | Wash `0xFFDCEEFF` alpha `tint*0.35` |
| `brightness`/`saturation` | Wash hitam/putih; saturasi via tint |
| `shadowOpacity/Spread/OffsetY` | `BoxShadow` |
| `button:true` → hover `brightness+0.2`, press `zRadius*0.8, shadowSpread*1.2` | `LiquidGlassButton` (persis) |
| `floating:true` → drag Pointer Events | `LiquidGlassFloating` (pan) |
| `bevelMode:1` dome, `cornerRadius==zRadius` | `LiquidGlassConfig.magnifier` + centre highlight |
| `LiquidGlass.init({root, glassElements})` | `LiquidGlass` / `LiquidGlassCard` membungkus child |
| Background sibling di dalam root (wajib, root tidak di-capture) | `LiquidGlassBackground` (blob orange/mint/sky di belakang scaffold) |

Default persis `defaults.ts`: blur 0, refraction 0.69, chromAberration 0.05,
edgeHighlight 0.05, specular 0, fresnel 1, distortion 0, cornerRadius 65,
zRadius 40, opacity 1, saturation 0, tint 0, brightness 0, shadowOpacity 0.30,
shadowSpread 10, shadowOffsetY 1, floating false, button false, bevelMode 0.
Preset **bening** (`LiquidGlassConfig.clear`) memakai demo "Frosted"
(`blurAmount:0.25, cornerRadius:30`) + specular/edge agar bevel terbaca di
canvas warm-cream.

File shader `assets/shaders/liquid_glass.frag` adalah port verbatim
`FS_GLASS` untuk referensi/Impeller masa depan (belum didaftarkan di
`pubspec.yaml` `shaders:` agar build web CI tidak gagal — painter Dart
adalah implementasi aktifnya).

## Perbaikan tabrakan UI/UX (screenshot)
1. **Sheet transparan** — `AppSettingsSheet`, `FinanceFeaturesSheet`,
   `ReminderSettingsSheet` dibuka `backgroundColor: transparent` tanpa
   background sendiri → dashboard menembus. Fix: caller pakai
   `surface` + shape 28, dan sheet dibungkus `Material(surface)`.
2. **AppBar kepotong "Cat..."** — 5 IconButton → 2 + `PopupMenuButton`
   overflow; judul font 16/w700, pill glass `LiquidGlassAppBar`.
3. **FAB menutupi kartu** — padding bawah ListView 108 → 180
   (FAB glass + bottom bar glass), padding atas 8 → 96 (di bawah pill AppBar).
4. **Bottom bar solid menutupi konten** — diganti `LiquidGlassBottomBar`
   pill melayang + `extendBody:true`.
5. **Kartu solid orange/putih** — Balance, PocketMoney, Metric, Account,
   Budget, Savings, Empty, Expense/Debt tile → `LiquidGlassCard` bening
   dengan tint primer, teks `onSurface` (bukan putih di atas orange).

## GH CLI (pairing persisten)
- Binary: `/home/user/bin/gh`, config: `/home/user/.gh-config/hosts.yml`
- Backup: `/home/user/gh-auth-backup/{hosts.yml,config.yml,restore-gh-auth.sh}`
- Restore setelah sandbox reset: `bash /home/user/gh-auth-backup/restore-gh-auth.sh`
- Build/test di GitHub Actions repo (`dart.yml`: analyze+test+web build,
  `android-release.yml` untuk tag `v*.*.*`).
