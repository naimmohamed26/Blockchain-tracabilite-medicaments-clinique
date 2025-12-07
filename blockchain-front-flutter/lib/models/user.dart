class User {
  final int id;
  final String username;
  final String nomComplet;
  final String email;
  final String role;
  final Organisation? organisation;

  User({
    required this.id,
    required this.username,
    required this.nomComplet,
    required this.email,
    required this.role,
    this.organisation,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      nomComplet: json['nomComplet'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String,
      organisation: json['organisation'] != null
          ? Organisation.fromJson(json['organisation'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'nomComplet': nomComplet,
      'email': email,
      'role': role,
      'organisation': organisation?.toJson(),
    };
  }
}

class Organisation {
  final int id;
  final String nom;
  final String? adresse;
  final String? type;

  Organisation({
    required this.id,
    required this.nom,
    this.adresse,
    this.type,
  });

  factory Organisation.fromJson(Map<String, dynamic> json) {
    return Organisation(
      id: json['id'] as int,
      nom: json['nom'] as String,
      adresse: json['adresse'] as String?,
      type: json['typeOrganisation'] as String? ?? json['type'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'adresse': adresse,
      'type': type,
    };
  }
}
