// ============================================================================
// pet_labels.dart — display labels derived from a PetInfo
// ============================================================================
// Presentation logic stays out of the model so PetInfo remains a plain data
// object (no global state, no UI strings).

import 'package:followcat/model/pet_info.dart';

class PetLabels {
  PetLabels._();

  static const List<String> genders = ['Male', 'Female', 'Spay'];

  static String gender(PetInfo pet) {
    final value = pet.gender;
    if (value is int && value > 0) {
      final index = value > genders.length ? genders.length : value;
      return genders[index - 1];
    }
    return '';
  }
}
