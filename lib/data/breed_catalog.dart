// ============================================================================
// breed_catalog.dart — the breed dictionary loaded at startup
// ============================================================================
// Extracted from the BaseData god object. Pure data + lookup; no UI flags and
// no persistence.

import 'package:followcat/model/breed_info.dart';

class BreedCatalog {
  static final BreedCatalog _instance = BreedCatalog._();
  late BreedInfo info;

  factory BreedCatalog() => _instance;
  BreedCatalog._();

  /// Resolve a breed display name to its server breed id.
  int breedId(bool isDog, String petName) {
    final list = isDog
        ? (info.dogModels ?? <PetIdInfo>[])
        : (info.catModels ?? <PetIdInfo>[]);
    return list.firstWhere((element) => element.breed == petName).id!;
  }
}
