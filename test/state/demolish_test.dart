import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/data/database.dart';
import 'package:math_city/domain/city/building_registry.dart';
import 'package:math_city/domain/city/chapter_one.dart';
import 'package:math_city/domain/city/construction_site.dart';
import 'package:math_city/state/city_provider.dart';
import 'package:math_city/state/player_provider.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer c;
  late int pid;
  late int cityId;
  late CityActions actions;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    final p = await db.createPlayer(
      name: 'tester',
      gradeLevel: 2,
      avatarConfigJson: '{}',
    );
    pid = p.id;
    cityId = (await db.cityForPlayer(pid)).id;
    await db.setGuideStep(pid, kChapterOneDone);
    c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    c.read(activePlayerIdProvider.notifier).selected = pid;
    await c.read(activePlayerProvider.future);
    actions = c.read(cityActionsProvider);
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });

  Future<int> place(String id, {int col = 0, int row = 0}) => db.placeBuilding(
    cityId: cityId,
    playerId: pid,
    buildingTypeId: id,
    gridX: col,
    gridY: row,
  );
  Future<BuildingPlacement?> find(int id) async =>
      (await db.placementsForCity(cityId)).where((p) => p.id == id).firstOrNull;
  Future<int> credit() async => (await db.getPlayerById(pid)).creditBalance;
  Future<int> population() async => (await db.cityForPlayer(pid)).population;

  test('half the price comes back as credit and the building goes', () async {
    final id = await place('duplex');
    await db.setCityPopulation(cityId, 8);

    expect(await actions.demolishBuilding(id), 60);

    expect(await find(id), isNull);
    expect(await credit(), 60);
    // People leave bit by bit, not all at once.
    expect(await population(), inInclusiveRange(1, 7));
    expect(
      (await c.read(demolishedBuildingProvider.future))?.buildingTypeId,
      'duplex',
    );
  });

  test('putting it back restores everything and takes the coins', () async {
    for (var i = 0; i < 7; i++) {
      await db.incrementRoundsPlayed(pid);
    }
    final id = await place('duplex', col: 1, row: 2);
    final before = (await find(id))!;
    await db.setCityPopulation(cityId, 5);
    for (var i = 0; i < 3; i++) {
      await db.incrementRoundsPlayed(pid);
    }

    await actions.demolishBuilding(id);
    expect(await actions.putBackBuilding(), isTrue);

    expect(await find(id), before, reason: 'same id, spot and age');
    expect(await credit(), 0);
    expect(await population(), 5, reason: 'no gain from doing and undoing');
    expect(await c.read(demolishedBuildingProvider.future), isNull);
    expect(await actions.putBackBuilding(), isFalse, reason: 'only once');
    expect(await credit(), 0);
  });

  test('the civic core stays', () async {
    final office = (await db.placementsForCity(
      cityId,
    )).singleWhere((p) => p.buildingTypeId == 'mayors_office');
    expect(await actions.demolishBuilding(office.id), isNull);
    expect(await find(office.id), isNotNull);
    expect(await credit(), 0);
  });

  test('not during chapter one', () async {
    final id = await place('single_home');
    await db.setGuideStep(pid, 1);
    expect(await actions.demolishBuilding(id), isNull);
    expect(await find(id), isNotNull);
  });

  test('not while it is being upgraded', () async {
    final id = await place('single_home');
    await db.startBuildingSite(
      cityId: cityId,
      playerId: pid,
      buildingTypeId: 'duplex',
      gridX: 0,
      gridY: 0,
      upgradesFromPlacementId: id,
    );
    expect(await actions.demolishBuilding(id), isNull);
    expect(await find(id), isNotNull);
    expect(await credit(), 0);
  });

  test('not while it hosts a party', () async {
    final id = await place('park');
    await db.startEventSite(
      cityId: cityId,
      playerId: pid,
      eventId: kBlockPartyId,
      venuePlacementId: id,
    );
    expect(await actions.demolishBuilding(id), isNull);
    expect(await find(id), isNotNull);
  });

  test('spending the refund ends the offer for good', () async {
    final id = await place('duplex');
    await actions.demolishBuilding(id);
    final start = await actions.startSite(
      BuildingGoal(type: findBuildingTypeById('school')!, col: 1, row: 1),
    );
    await actions.applyCredit(start.siteId!);

    expect(await c.read(demolishedBuildingProvider.future), isNull);
    // Cancelling brings the credit back, but not the offer.
    await actions.cancelSite(start.siteId!);
    expect(await credit(), 60);
    expect(await c.read(demolishedBuildingProvider.future), isNull);
    expect(await actions.putBackBuilding(), isFalse);
  });

  test('a second demolition replaces the first offer', () async {
    final a = await place('duplex');
    final b = await place('farmhouse', col: 2);
    await actions.demolishBuilding(a);
    await actions.demolishBuilding(b);
    expect(await credit(), 105);

    expect(await actions.putBackBuilding(), isTrue);
    expect(await find(a), isNull);
    expect(await find(b), isNotNull);
    expect(await credit(), 60);
  });

  test('a city reset forgets it', () async {
    final id = await place('duplex');
    await actions.demolishBuilding(id);
    await db.resetCityForPlayer(pid);
    expect(await db.demolishedForCity(cityId), isNull);
  });
}
