// ============================================================================
// weight_options.dart — weight picker labels
// ============================================================================
// Presentation options belong to the UI layer, not to the PetInfo model. The
// unit comes from the user's confirmation settings.

import 'package:followcat/data/session_store.dart';

class WeightOptions {
  WeightOptions._();

  /// 1..40 for cats, 1..300 for dogs, suffixed with the user's weight unit.
  static List<String> forPet({required bool isDog}) {
    final unit = SessionStore().confInfo.weightCompany;
    final max = isDog ? 300 : 40;
    return [for (var i = 1; i <= max; i++) '$i $unit'];
  }
}
