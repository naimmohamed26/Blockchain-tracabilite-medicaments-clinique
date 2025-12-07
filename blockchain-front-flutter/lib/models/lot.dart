import 'medicament.dart';

class Lot {
  final int id;
  final String numeroLot;
  final String? dateFabrication;
  final String? datePeremption;
  final int quantite;
  final Medicament medicament;

  Lot({
    required this.id,
    required this.numeroLot,
    this.dateFabrication,
    this.datePeremption,
    required this.quantite,
    required this.medicament,
  });

  factory Lot.fromJson(Map<String, dynamic> json) {
    return Lot(
      id: json['id'] as int,
      numeroLot: json['numeroLot'] as String,
      dateFabrication: json['dateFabrication'] as String?,
      datePeremption: json['datePeremption'] as String?,
      quantite: json['quantite'] as int,
      medicament:
          Medicament.fromJson(json['medicament'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'numeroLot': numeroLot,
      'dateFabrication': dateFabrication,
      'datePeremption': datePeremption,
      'quantite': quantite,
      'medicament': medicament.toJson(),
    };
  }
}
