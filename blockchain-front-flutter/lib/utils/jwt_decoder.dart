import 'dart:convert';

class JwtDecoder {
  /// Décode un JWT et retourne le payload
  static Map<String, dynamic>? decode(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return null;
      }

      // Le payload est la deuxième partie
      final payload = parts[1];

      // Ajouter le padding si nécessaire pour le base64
      String normalizedPayload = payload;
      switch (payload.length % 4) {
        case 1:
          normalizedPayload += '===';
          break;
        case 2:
          normalizedPayload += '==';
          break;
        case 3:
          normalizedPayload += '=';
          break;
      }

      // Décoder le base64
      final decoded = utf8.decode(base64Url.decode(normalizedPayload));
      return json.decode(decoded) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Extrait le username du JWT
  static String? getUsername(String token) {
    final payload = decode(token);
    return payload?['sub'] as String?;
  }

  /// Extrait les rôles du JWT
  static List<String>? getRoles(String token) {
    final payload = decode(token);
    if (payload == null) return null;

    // Les rôles peuvent être dans différents champs selon le backend
    if (payload.containsKey('roles')) {
      final roles = payload['roles'];
      if (roles is List) {
        return roles.map((e) => e.toString()).toList();
      }
    }

    if (payload.containsKey('authorities')) {
      final authorities = payload['authorities'];
      if (authorities is List) {
        return authorities
            .map((e) => e.toString().replaceAll('ROLE_', ''))
            .toList();
      }
    }

    if (payload.containsKey('role')) {
      return [payload['role'].toString()];
    }

    return null;
  }

  /// Vérifie si l'utilisateur a le rôle ADMIN
  static bool isAdmin(String token) {
    final roles = getRoles(token);
    if (roles == null) return false;
    return roles.any((role) =>
        role.toUpperCase() == 'ADMIN' || role.toUpperCase() == 'ROLE_ADMIN');
  }
}
