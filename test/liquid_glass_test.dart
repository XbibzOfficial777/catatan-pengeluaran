import 'package:catatan_pengeluaran/core/liquid_glass_config.dart';
import 'package:catatan_pengeluaran/widgets/liquid_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LiquidGlassConfig defaults match defaults.ts', () {
    test('defaults are exact port of @ybouane/liquidglass DEFAULTS', () {
      const d = LiquidGlassConfig.defaults;
      expect(d.blurAmount, 0.0);
      expect(d.refraction, 0.69);
      expect(d.chromAberration, 0.05);
      expect(d.edgeHighlight, 0.05);
      expect(d.specular, 0.0);
      expect(d.fresnel, 1.0);
      expect(d.distortion, 0.0);
      expect(d.cornerRadius, 65);
      expect(d.zRadius, 40);
      expect(d.opacity, 1.0);
      expect(d.saturation, 0.0);
      expect(d.tintStrength, 0.0);
      expect(d.brightness, 0.0);
      expect(d.shadowOpacity, 0.30);
      expect(d.shadowSpread, 10);
      expect(d.shadowOffsetY, 1);
      expect(d.floating, isFalse);
      expect(d.button, isFalse);
      expect(d.bevelMode, 0);
    });

    test('clear preset is bening (blurred, specular, soft shadow)', () {
      expect(LiquidGlassConfig.clear.blurAmount, greaterThan(0));
      expect(LiquidGlassConfig.clear.specular, greaterThan(0));
      expect(LiquidGlassConfig.clear.cornerRadius, lessThan(65));
    });

    test('magnifier preset is dome with cornerRadius == zRadius', () {
      expect(LiquidGlassConfig.magnifier.bevelMode, 1);
      expect(
        LiquidGlassConfig.magnifier.cornerRadius,
        LiquidGlassConfig.magnifier.zRadius,
      );
      expect(LiquidGlassConfig.magnifier.refraction, 1.2);
    });

    test('button preset enables button mode', () {
      expect(LiquidGlassConfig.buttonPreset.button, isTrue);
    });

    test('copyWith preserves unspecified fields', () {
      final c = LiquidGlassConfig.clear.copyWith(blurAmount: 0.5);
      expect(c.blurAmount, 0.5);
      expect(c.refraction, LiquidGlassConfig.clear.refraction);
    });
  });

  group('LiquidGlass widgets', () {
    Widget wrap(Widget child) {
      return MaterialApp(
        home: Scaffold(
          body: LiquidGlassBackground(child: Center(child: child)),
        ),
      );
    }

    testWidgets('LiquidGlass renders child with BackdropFilter', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const LiquidGlass(child: Text('Halo'))),
      );
      expect(find.text('Halo'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsWidgets);
      expect(find.byType(LiquidGlass), findsOneWidget);
    });

    testWidgets('LiquidGlassCard renders and taps', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        wrap(
          LiquidGlassCard(
            onTap: () => tapped = true,
            child: const Text('Kartu'),
          ),
        ),
      );
      await tester.tap(find.text('Kartu'));
      expect(tapped, isTrue);
    });

    testWidgets('LiquidGlassButton renders label', (tester) async {
      await tester.pumpWidget(
        wrap(
          LiquidGlassButton(
            onPressed: () {},
            child: const Text('Catat'),
          ),
        ),
      );
      expect(find.text('Catat'), findsOneWidget);
    });

    testWidgets('LiquidGlassBottomBar shows destinations', (tester) async {
      var selected = -1;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassBottomBar(
              selectedIndex: 0,
              onDestinationSelected: (i) => selected = i,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  label: 'Ringkasan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_outlined),
                  label: 'Pengeluaran',
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Ringkasan'), findsOneWidget);
      expect(find.text('Pengeluaran'), findsOneWidget);
      await tester.tap(find.text('Pengeluaran'));
      expect(selected, 1);
    });

    testWidgets('LiquidGlass in bottomNavigationBar does not expand to full screen (v1.6.0 oval bug)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: const Center(child: Text('Konten')),
            bottomNavigationBar: LiquidGlassBottomBar(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  label: 'Ringkasan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_outlined),
                  label: 'Pengeluaran',
                ),
              ],
            ),
          ),
        ),
      );
      final barSize = tester.getSize(find.byType(LiquidGlassBottomBar));
      // Bar harus setinggi pill (~64 + padding), bukan setinggi layar.
      expect(barSize.height, lessThan(120));
      expect(barSize.width, lessThanOrEqualTo(360));
      expect(find.text('Konten'), findsOneWidget);
    });

    testWidgets('LiquidGlassCard in ListView sizes to content, not viewport', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: const [
                LiquidGlassCard(child: Text('Kartu pendek')),
                SizedBox(height: 8),
                LiquidGlassCard(child: Text('Kartu kedua')),
              ],
            ),
          ),
        ),
      );
      final cardSize = tester.getSize(find.text('Kartu pendek'));
      expect(cardSize.height, lessThan(120));
    });

    test('clearLight preset has no backdrop blur (ringan untuk list)', () {
      expect(LiquidGlassConfig.clearLight.useBackdropBlur, isFalse);
      expect(LiquidGlassConfig.clear.useBackdropBlur, isTrue);
    });

    testWidgets('LiquidGlassCard default is light (no BackdropFilter)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LiquidGlassCard(child: Text('Ringan')),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('LiquidGlassCard enableBlur:true uses BackdropFilter', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LiquidGlassCard(
              enableBlur: true,
              child: Text('Hero'),
            ),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsWidgets);
    });

    testWidgets('Bottom bar can be swiped to switch tab', (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassBottomBar(
              selectedIndex: selected,
              onDestinationSelected: (i) => selected = i,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  label: 'Ringkasan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_outlined),
                  label: 'Pengeluaran',
                ),
                NavigationDestination(
                  icon: Icon(Icons.handshake_outlined),
                  label: 'Hutang',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.drag(
        find.byType(LiquidGlassBottomBar),
        const Offset(-120, 0),
      );
      await tester.pumpAndSettle();
      expect(selected, 1);
      await tester.drag(
        find.byType(LiquidGlassBottomBar),
        const Offset(120, 0),
      );
      await tester.pumpAndSettle();
      // selectedIndex prop masih 0 di test (stateless), drag kanan dari 0 tidak pindah
      expect(selected, 1);
    });

    testWidgets('LiquidGlassAppBar fits narrow screen without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: LiquidGlassAppBar(
              title: const Text('Catatan Pengeluaran'),
              actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.menu))],
            ),
            body: const LiquidGlassBackground(),
          ),
        ),
      );
      expect(find.text('Catatan Pengeluaran'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
