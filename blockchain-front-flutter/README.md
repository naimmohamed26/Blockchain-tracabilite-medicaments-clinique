# Blockchain Frontend Flutter - TraceMed

Application Flutter pour le système de traçabilité blockchain de médicaments.

## 🚀 Installation

```bash
# Installer Flutter (si pas déjà installé)
# Télécharger depuis https://flutter.dev

# Vérifier l'installation
flutter doctor

# Installer les dépendances
cd blockchain-front-flutter
flutter pub get

# Lancer l'application
flutter run
```

## 📋 Prérequis

- Flutter SDK 3.0.0 ou supérieur
- Dart SDK
- Backend Spring Boot démarré sur `http://localhost:8080`
- Pour Android : Android Studio / Android SDK
- Pour iOS : Xcode (macOS uniquement)

## 🏗️ Structure du projet

```
blockchain-front-flutter/
├── lib/
│   ├── models/          # Modèles de données
│   ├── services/        # Services API
│   ├── providers/       # State management (Provider)
│   ├── screens/         # Écrans de l'application
│   └── main.dart        # Point d'entrée
├── pubspec.yaml         # Dépendances
└── README.md
```

## 🔑 Authentification

- **Compte admin par défaut**: `admin` / `admin123`
- Le token JWT est stocké dans SharedPreferences
- Les requêtes API incluent automatiquement le token dans les headers

## 📡 API Backend

L'application consomme les mêmes APIs que le frontend React :

- `/api/auth/login` - Connexion
- `/api/auth/register` - Inscription
- `/api/users/**` - Gestion des utilisateurs (Admin)
- `/api/organisations/**` - Gestion des organisations
- `/api/medicaments/**` - Gestion des médicaments
- `/api/lots/**` - Gestion des lots
- `/api/colis/**` - Gestion des colis
- `/api/transferts/**` - Gestion des transferts
- `/api/audit/**` - Audit blockchain

## 🎨 Technologies

- **Flutter** - Framework UI
- **Dart** - Langage de programmation
- **Provider** - State management
- **Dio** - Client HTTP
- **SharedPreferences** - Stockage local

## 📦 Build

```bash
# Build Android APK
flutter build apk

# Build iOS
flutter build ios

# Build Web
flutter build web
```

## 🔧 Configuration

Pour changer l'URL du backend, modifier `lib/services/api_service.dart` :

```dart
static const String baseUrl = 'http://votre-serveur:8080/api';
```

## 📱 Fonctionnalités

- ✅ Authentification JWT
- ✅ Dashboard avec statistiques
- ✅ Gestion des colis (liste, réception, historique)
- ✅ Gestion des transferts
- ✅ Audit blockchain
- ⏳ Pages d'administration (en cours)

## 🐛 Résolution de problèmes

### Erreur de connexion au backend

1. Vérifier que le backend est démarré
2. Vérifier l'URL dans `api_service.dart`
3. Pour Android, utiliser `10.0.2.2` au lieu de `localhost`
4. Pour iOS, utiliser l'IP locale de votre machine

### Erreur de build

```bash
flutter clean
flutter pub get
flutter run
```
