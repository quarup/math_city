/// Taking a finished building down (city_builder.md §8.11): what comes back,
/// which buildings can go, and what the town loses.
///
/// Pure Dart: no Flutter / Flame / Drift imports.
library;

import 'package:math_city/domain/city/building_type.dart';
import 'package:math_city/domain/city/population_model.dart';
import 'package:math_city/domain/city/upgrade_ladders.dart';

/// Coins that come back as credit for taking [type] down: half of its full
/// price, rounded down. A rung's `coinCost` is its ladder's running total,
/// so what was paid for upgrades counts too.
int demolitionRefund(BuildingType type) => type.coinCost ~/ 2;

/// Whether [type] can ever be taken down. The civic core (mayor's office →
/// town hall → city hall) cannot: a city always has exactly one.
bool canDemolish(BuildingType type) =>
    !(ladderOf('mayors_office')?.contains(type.id) ?? false);

/// The gating service (`power`, `water`, …) the town would run short of if
/// [type] went, or null when it can do without. [placed] is one
/// [BuildingType] per placement, [type]'s own included.
///
/// Only speaks up when people really would leave: the city could no longer
/// hold [population], and this service is below it.
String? serviceLostWithout(
  BuildingType type, {
  required List<BuildingType> placed,
  required int population,
}) {
  final after = [...placed]..remove(type);
  if (populationCapacity(after) >= population) return null;
  String? lost;
  var lostCap = population;
  for (final id in gatingServiceIds) {
    if ((type.serviceProvision[id] ?? 0) == 0) continue;
    final cap = after.fold(
      serviceFreeAllowance,
      (sum, b) => sum + (b.serviceProvision[id] ?? 0),
    );
    if (cap < lostCap) {
      lost = id;
      lostCap = cap;
    }
  }
  return lost;
}
