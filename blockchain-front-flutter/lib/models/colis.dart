class ColisPhysique {
  final int id;
  final String identifiantColis;
  final String? dateEmballage;
  final String statut;
  final LotInfo? lot;
  final OrganisationInfo? proprietaireActuel;

  ColisPhysique({
    required this.id,
    required this.identifiantColis,
    this.dateEmballage,
    required this.statut,
    this.lot,
    this.proprietaireActuel,
  });

  factory ColisPhysique.fromJson(Map<String, dynamic> json) {
    return ColisPhysique(
      id: json['id'] as int,
      identifiantColis: json['identifiantColis'] as String,
      dateEmballage: json['dateEmballage'] as String?,
      statut: json['statut'] as String,
      lot: json['lot'] != null ? LotInfo.fromJson(json['lot']) : null,
      proprietaireActuel: json['proprietaireActuel'] != null
          ? OrganisationInfo.fromJson(json['proprietaireActuel'])
          : null,
    );
  }
}

class LotInfo {
  final int id;
  final String numeroLot;
  final MedicamentInfo? medicament;

  LotInfo({
    required this.id,
    required this.numeroLot,
    this.medicament,
  });

  factory LotInfo.fromJson(Map<String, dynamic> json) {
    return LotInfo(
      id: json['id'] as int,
      numeroLot: json['numeroLot'] as String,
      medicament: json['medicament'] != null
          ? MedicamentInfo.fromJson(json['medicament'])
          : null,
    );
  }
}

class MedicamentInfo {
  final int id;
  final String nom;
  final String? codeGTIN;

  MedicamentInfo({
    required this.id,
    required this.nom,
    this.codeGTIN,
  });

  factory MedicamentInfo.fromJson(Map<String, dynamic> json) {
    return MedicamentInfo(
      id: json['id'] as int,
      nom: json['nom'] as String,
      codeGTIN: json['codeGTIN'] as String?,
    );
  }
}

class OrganisationInfo {
  final int id;
  final String nom;
  final String? typeOrganisation;

  OrganisationInfo({
    required this.id,
    required this.nom,
    this.typeOrganisation,
  });

  factory OrganisationInfo.fromJson(Map<String, dynamic> json) {
    return OrganisationInfo(
      id: json['id'] as int,
      nom: json['nom'] as String,
      typeOrganisation: json['typeOrganisation'] as String?,
    );
  }
}
