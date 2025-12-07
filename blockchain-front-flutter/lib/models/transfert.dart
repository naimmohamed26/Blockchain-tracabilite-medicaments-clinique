import 'colis.dart';
import 'user.dart';

class DemandeTransfert {
  final int id;
  final User demandeur;
  final Organisation organisationSource;
  final Organisation organisationDestination;
  final List<ColisPhysique> colis;
  final String statut;
  final String dateCreation;
  final String? dateApprobation;

  DemandeTransfert({
    required this.id,
    required this.demandeur,
    required this.organisationSource,
    required this.organisationDestination,
    required this.colis,
    required this.statut,
    required this.dateCreation,
    this.dateApprobation,
  });

  factory DemandeTransfert.fromJson(Map<String, dynamic> json) {
    return DemandeTransfert(
      id: json['id'] as int,
      demandeur: User.fromJson(json['demandeur']),
      organisationSource: Organisation.fromJson(json['organisationSource']),
      organisationDestination:
          Organisation.fromJson(json['organisationDestination']),
      colis: (json['colis'] as List<dynamic>?)
              ?.map((e) => ColisPhysique.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      statut: json['statut'] as String,
      dateCreation: json['dateCreation'] as String,
      dateApprobation: json['dateApprobation'] as String?,
    );
  }
}
