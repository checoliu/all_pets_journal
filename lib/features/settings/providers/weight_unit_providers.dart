import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/weight_unit.dart';

class WeightUnitPreferenceNotifier extends Notifier<WeightUnitPreference> {
  @override
  WeightUnitPreference build() => WeightUnitPreference.byPet;

  void select(WeightUnitPreference preference) {
    state = preference;
  }
}

final weightUnitPreferenceProvider =
    NotifierProvider<WeightUnitPreferenceNotifier, WeightUnitPreference>(
      WeightUnitPreferenceNotifier.new,
    );
