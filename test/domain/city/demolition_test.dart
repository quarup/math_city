import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/city/building_registry.dart';
import 'package:math_city/domain/city/building_type.dart';
import 'package:math_city/domain/city/demolition.dart';
import 'package:math_city/domain/city/population_model.dart';

BuildingType _t(String id) => findBuildingTypeById(id)!;

void main() {
  test('half the full price comes back, upgrades included', () {
    expect(demolitionRefund(_t('duplex')), 60);
    // 60 + 60 + 180 paid up the ladder.
    expect(demolitionRefund(_t('townhouse_row')), 150);
    expect(demolitionRefund(_t('farmhouse')), 45);
  });

  test('only the civic core can never go', () {
    expect(
      buildingRegistry.where((b) => !canDemolish(b)).map((b) => b.id),
      unorderedEquals(['mayors_office', 'town_hall', 'city_hall']),
    );
  });

  group('serviceLostWithout', () {
    // Plenty of homes, each gating service covered once.
    final town = [
      for (var i = 0; i < 20; i++) _t('townhouse_row'),
      _t('power_plant'),
      _t('clinic'),
      _t('waste_management'),
      _t('water_tower'),
    ];

    test('names the service a full town would run short of', () {
      final full = populationCapacity(town);
      for (final (id, service) in [
        ('power_plant', 'power'),
        ('clinic', 'clinic'),
        ('waste_management', 'waste'),
        ('water_tower', 'water'),
      ]) {
        expect(
          serviceLostWithout(_t(id), placed: town, population: full),
          service,
        );
      }
    });

    test('silent for a town small enough to do without', () {
      expect(
        serviceLostWithout(_t('power_plant'), placed: town, population: 10),
        isNull,
      );
    });

    test('silent when a second one covers it', () {
      final two = [...town, _t('power_station')];
      expect(
        serviceLostWithout(
          _t('power_plant'),
          placed: two,
          population: populationCapacity(town),
        ),
        isNull,
      );
    });

    test('silent for a building that gives no gating service', () {
      expect(
        serviceLostWithout(
          _t('townhouse_row'),
          placed: [_t('townhouse_row')],
          population: 20,
        ),
        isNull,
      );
    });
  });
}
