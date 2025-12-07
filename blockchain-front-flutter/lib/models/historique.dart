import 'colis.dart';
import 'user.dart';

class ColisHistoriqueDto {
  final ColisPhysique colis;
  final List<EvenementColis> evenements;

  ColisHistoriqueDto({
    required this.colis,
    required this.evenements,
  });

  factory ColisHistoriqueDto.fromJson(Map<String, dynamic> json) {
    return ColisHistoriqueDto(
      colis: ColisPhysique.fromJson(json['colis']),
      evenements: (json['evenements'] as List<dynamic>)
          .map((e) => EvenementColis.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class EvenementColis {
  final int id;
  final String typeEvenement;
  final String dateEvenement;
  final String hashEvenement;
  final String? hashPrecedent;
  final User utilisateur;
  final Organisation organisation;

  EvenementColis({
    required this.id,
    required this.typeEvenement,
    required this.dateEvenement,
    required this.hashEvenement,
    this.hashPrecedent,
    required this.utilisateur,
    required this.organisation,
  });

  factory EvenementColis.fromJson(Map<String, dynamic> json) {
    return EvenementColis(
      id: json['id'] as int,
      typeEvenement: json['typeEvenement'] as String,
      dateEvenement: json['dateEvenement'] as String,
      hashEvenement: json['hashEvenement'] as String,
      hashPrecedent: json['hashPrecedent'] as String?,
      utilisateur: User.fromJson(json['utilisateur'] ?? json['realisePar']),
      organisation: Organisation.fromJson(
          json['organisation'] ?? json['realiseParOrganisation']),
    );
  }
}
