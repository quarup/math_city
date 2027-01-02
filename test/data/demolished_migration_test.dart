import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/data/database.dart';

/// Schema v23 adds the table behind *Put it back*. A city saved by v22 must
/// come through untouched (CLAUDE.md *Preserving player data*).
void main() {
  test('v22 → v23 keeps the city and can take a building down', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = Directory.systemTemp.createTempSync('math_city_v23');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    final player = await old.createPlayer(
      name: 'Ada',
      gradeLevel: 3,
      avatarConfigJson: '{}',
    );
    final city = await old.cityForPlayer(player.id);
    final home = await old.placeBuilding(
      cityId: city.id,
      playerId: player.id,
      buildingTypeId: 'duplex',
      gridX: 0,
      gridY: 0,
    );
    await old.addCredit(player.id, 7);
    final before = await old.placementsForCity(city.id);
    // Wind it back to v22.
    await old.customStatement('DROP TABLE demolished_buildings');
    await old.customStatement('PRAGMA user_version = 22');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.placementsForCity(city.id), before);
    expect((await db.getPlayerById(player.id)).creditBalance, 7);
    expect(await db.demolishedForCity(city.id), isNull);

    expect(
      await db.demolishBuilding(home, playerId: player.id, refund: 60),
      isTrue,
    );
    expect(await db.putBackDemolished(city.id, playerId: player.id), isTrue);
    expect(await db.placementsForCity(city.id), unorderedEquals(before));
  });
}
