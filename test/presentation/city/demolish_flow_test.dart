import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/data/database.dart';
import 'package:math_city/domain/city/building_registry.dart';
import 'package:math_city/domain/city/chapter_one.dart';
import 'package:math_city/domain/city/land_blocks.dart';
import 'package:math_city/game/city/iso_city_game.dart';
import 'package:math_city/game/city/land_window.dart';
import 'package:math_city/presentation/city/city_screen.dart';
import 'package:math_city/presentation/city/demolish_sheet.dart';
import 'package:math_city/presentation/theme/app_theme.dart';
import 'package:math_city/state/player_provider.dart';

/// Taking a building down, played with real taps on the map: Move → bin →
/// hold → *Put it back* (city_builder.md §8.11).
const _sizes = <String, Size>{
  'small phone': Size(360, 616),
  'Pixel 7': Size(411, 866),
  'iPhone on its side': Size(844, 390),
  'iPad': Size(820, 1100),
};

const _bin = 'Take it down';

void main() {
  late AppDatabase db;
  late int pid;
  late int cityId;
  late int duplexId;

  Future<void> frames(WidgetTester tester, [int n = 8]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, Size size, {int? guideStep}) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    final p = await db.createPlayer(
      name: 'Robin',
      gradeLevel: 2,
      avatarConfigJson: '{}',
    );
    pid = p.id;
    cityId = (await db.cityForPlayer(pid)).id;
    await db.setGuideStep(pid, guideStep ?? kChapterOneDone);
    duplexId = await db.placeBuilding(
      cityId: cityId,
      playerId: pid,
      buildingTypeId: 'duplex',
      gridX: 0,
      gridY: 0,
    );
    final c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(c.dispose);
    c.read(activePlayerIdProvider.notifier).selected = pid;
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(theme: AppTheme.light, home: const CityScreen()),
      ),
    );
    await frames(tester, 12);
  }

  Future<void> tapTile(WidgetTester tester, int col, int row) async {
    final game = tester
        .widget<GameWidget<IsoCityGame>>(find.byType(GameWidget<IsoCityGame>))
        .game!;
    final window = computeLandWindow(
      ownedTilesOf(await db.ownedBlocksForCity(cityId)),
      null,
      margin: kCountrysideMargin,
    );
    final at = game.screenPointOfTile(
      col - window.minCol,
      row - window.minRow,
    );
    await tester.tapAt(Offset(at.x, at.y));
    await frames(tester, 6);
  }

  Future<void> pickUp(WidgetTester tester, int col, int row) async {
    await tapTile(tester, col, row);
    await tester.tap(find.text('Move'));
    await frames(tester, 3);
  }

  Future<bool> stands() async =>
      (await db.placementsForCity(cityId)).any((p) => p.id == duplexId);

  for (final MapEntry(key: label, value: size) in _sizes.entries) {
    testWidgets('$label: move, hold, put it back', (tester) async {
      await open(tester, size);
      await tapTile(tester, 0, 0);
      expect(find.text('Duplex'), findsOneWidget);
      expect(find.byTooltip(_bin), findsNothing, reason: 'only inside Move');

      await tester.tap(find.text('Move'));
      await frames(tester, 3);
      await tester.tap(find.byTooltip(_bin));
      await frames(tester);
      expect(find.text('Take down this duplex?'), findsOneWidget);
      expect(
        find.text('You get 60 coins back (half of what it cost).'),
        findsOneWidget,
      );
      expect(find.text('8 people lose their home.'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // A tap, or letting go early, takes nothing down and explains itself.
      await tester.tap(find.byType(HoldToConfirmButton));
      await tester.pump();
      expect(find.text('Press and hold'), findsOneWidget);
      var finger = await tester.startGesture(
        tester.getCenter(find.byType(HoldToConfirmButton)),
      );
      await frames(tester, 10);
      expect(find.text('Keep holding…'), findsOneWidget);
      await finger.up();
      await frames(tester, 10);
      expect(await stands(), isTrue);

      // Keep it: back to moving, nothing lost.
      await tester.tap(find.text('Keep it'));
      await frames(tester);
      expect(find.text('Moving Duplex'), findsOneWidget);
      expect(await stands(), isTrue);

      // Held all the way, with a wobble: it goes, and the offer stays up.
      await tester.tap(find.byTooltip(_bin));
      await frames(tester);
      finger = await tester.startGesture(
        tester.getCenter(find.byType(HoldToConfirmButton)),
      );
      await frames(tester);
      await finger.moveBy(const Offset(25, 6));
      await frames(tester, 9);
      await finger.up();
      await frames(tester, 14);
      expect(await stands(), isFalse);
      expect((await db.getPlayerById(pid)).creditBalance, 60);
      expect(find.text('Duplex taken down'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Put it back'));
      await frames(tester);
      expect(await stands(), isTrue);
      expect((await db.getPlayerById(pid)).creditBalance, 0);
      expect(find.text('Duplex taken down'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the offer waits while the plot is in use', (tester) async {
    await open(tester, _sizes['Pixel 7']!);
    await db.demolishBuilding(duplexId, playerId: pid, refund: 60);
    await db.placeBuilding(
      cityId: cityId,
      playerId: pid,
      buildingTypeId: 'farmhouse',
      gridX: 0,
      gridY: 0,
    );
    await tester.pumpWidget(const SizedBox());
    final c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(c.dispose);
    c.read(activePlayerIdProvider.notifier).selected = pid;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(theme: AppTheme.light, home: const CityScreen()),
      ),
    );
    await frames(tester, 12);
    expect(find.text('Put it back'), findsNothing);
  });

  testWidgets('no bin for the mayor’s office', (tester) async {
    await open(tester, _sizes['Pixel 7']!);
    final office = (await db.placementsForCity(
      cityId,
    )).singleWhere((p) => p.buildingTypeId == 'mayors_office');
    await pickUp(tester, office.gridX, office.gridY);
    expect(find.text("Moving Mayor's office"), findsOneWidget);
    expect(find.byTooltip(_bin), findsNothing);
  });

  testWidgets('no bin in chapter one', (tester) async {
    await open(tester, _sizes['Pixel 7']!, guideStep: kMoveStep);
    await pickUp(tester, 0, 0);
    expect(find.text('Moving Duplex'), findsOneWidget);
    expect(find.byTooltip(_bin), findsNothing);
  });

  testWidgets('warns when the town needs its power', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: DemolishSheet(
            type: findBuildingTypeById('power_plant')!,
            lostService: 'power',
          ),
        ),
      ),
    );
    expect(
      find.text('The town needs its power. Without it, people will move away.'),
      findsOneWidget,
    );
    expect(find.textContaining('home.'), findsNothing);
  });
}
