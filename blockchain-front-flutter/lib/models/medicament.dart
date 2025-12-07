class Medicament {
  final int id;
  final String? codeGTIN;
  final String nom;
  final String? forme;
  final String? dosage;
  final String? conditionnement;

  Medicament({
    required this.id,
    this.codeGTIN,
    required this.nom,
    this.forme,
    this.dosage,
    this.conditionnement,
  });

  factory Medicament.fromJson(Map<String, dynamic> json) {
    return Medicament(
      id: json['id'] as int,
      codeGTIN: json['codeGTIN'] as String?,
      nom: json['nom'] as String,
      forme: json['forme'] as String?,
      dosage: json['dosage'] as String?,
      conditionnement: json['conditionnement'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'codeGTIN': codeGTIN,
      'nom': nom,
      'forme': forme,
      'dosage': dosage,
      'conditionnement': conditionnement,
    };
  }
}
