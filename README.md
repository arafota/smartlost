# Smart Lost & Found - Guide de configuration

## 📋 Prérequis

- Flutter SDK (3.0.0 ou supérieur)
- Compte Supabase gratuit
- Android Studio / VS Code
- Un émulateur Android ou iOS (ou un appareil physique)

## 🚀 Installation

### 1. Configuration de Supabase

1. Créez un compte gratuit sur [https://supabase.com](https://supabase.com)
2. Créez un nouveau projet
3. Attendez que le projet soit complètement initialisé
4. Allez dans **Settings** > **API**
5. Copiez votre **Project URL** et **anon/public key**

### 2. Configuration de la base de données

Dans votre projet Supabase, allez dans **SQL Editor** et exécutez le script suivant :

```sql
-- Créer la table objects
CREATE TABLE objects (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  location TEXT NOT NULL,
  date TIMESTAMP NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('lost', 'found')),
  image_url TEXT,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Activer Row Level Security
ALTER TABLE objects ENABLE ROW LEVEL SECURITY;

-- Politiques RLS
CREATE POLICY "Tout le monde peut voir les objets"
  ON objects FOR SELECT
  USING (true);

CREATE POLICY "Les utilisateurs peuvent créer des objets"
  ON objects FOR INSERT
  WITH  CHECK (auth.uid() = user_id);

CREATE POLICY "Les utilisateurs peuvent modifier leurs objets"
  ON objects FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Les utilisateurs peuvent supprimer leurs objets"
  ON objects FOR DELETE
  USING (auth.uid() = user_id);

-- Index pour les performances
CREATE INDEX idx_objects_status ON objects(status);
CREATE INDEX idx_objects_category ON objects(category);
CREATE INDEX idx_objects_location ON objects(location);
CREATE INDEX idx_objects_date ON objects(date DESC);
CREATE INDEX idx_objects_user_id ON objects(user_id);
```

### 3. Configuration du Storage

1. Dans votre projet Supabase, allez dans **Storage**
2. Cliquez sur **Create a new bucket**
3. Nom du bucket: `object-images`
4. Cochez **Public bucket**
5. Cliquez sur **Create bucket**

Ensuite, configurez les politiques de storage dans **SQL Editor** :

```sql
-- Politiques de storage
CREATE POLICY "Tout le monde peut voir les images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'object-images');

CREATE POLICY "Utilisateurs authentifiés peuvent uploader"
  ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'object-images' AND auth.role() = 'authenticated');

CREATE POLICY "Utilisateurs peuvent supprimer leurs images"
  ON storage.objects FOR DELETE
  USING (bucket_id = 'object-images' AND auth.uid() = owner);
```

### 4. Configuration de l'application Flutter

1. Ouvrez le fichier `lib/config/supabase_config.dart`
2. Remplacez les valeurs par vos credentials Supabase:

```dart
static const String supabaseUrl = 'VOTRE_PROJECT_URL';
static const String supabaseAnonKey = 'VOTRE_ANON_KEY';
```

### 5. Installation des dépendances

```bash
cd smartlost
flutter pub get
```

## ▶️ Lancement de l'application

### Sur émulateur Android/iOS

```bash
flutter run
```

### Sur navigateur web

```bash
flutter run -d chrome
```

## ✨ Fonctionnalités

- ✅ **Authentification** : Inscription et connexion sécurisées
- ✅ **Déclaration d'objets** : Perdu ou trouvé avec photo
- ✅ **Recherche avancée** : Par catégorie, lieu, mot-clé
- ✅ **Temps réel** : Mises à jour automatiques
- ✅ **Mode sombre** : Interface adaptative
- ✅ **Images** : Upload et compression automatique
- ✅ **Contact** : Messagerie par email

## 📱 Utilisation

1. **Inscription** : Créez un compte avec email et mot de passe
2. **Déclarer un objet** : Cliquez sur le bouton "+" flottant
3. **Chercher** : Utilisez la barre de recherche et les filtres
4. **Contacter** : Cliquez sur un objet pour voir les détails et contacter le propriétaire

## 🎨 Personnalisation

Les couleurs et le thème peuvent être modifiés dans :
- `lib/theme/app_colors.dart` - Couleurs de l'application
- `lib/theme/app_theme.dart` - Thème général

## 🐛 Débogage

Si vous rencontrez des erreurs :

1. Vérifiez que Supabase est correctement configuré
2. Assurez-vous que les credentials dans `supabase_config.dart` sont corrects
3. Vérifiez que le bucket `object-images` existe et est public
4. Exécutez `flutter clean` puis `flutter pub get`

## 📄 Structure du projet

```
lib/
├── config/          # Configuration Supabase
├── models/          # Modèles de données
├── providers/       # State management (Provider)
├── screens/         # Écrans de l'application
│   ├── auth/       # Authentification
│   ├── home/       # Page d'accueil
│   ├── objects/    # Gestion des objets
│   └── profile/    # Profil utilisateur
├── services/        # Services (API, Storage)
├── theme/           # Thème et couleurs
├── widgets/         # Composants réutilisables
└── main.dart        # Point d'entrée
```

## 🚀 Déployement

Pour builder l'application pour production :

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

**Web:**
```bash
flutter build web --release
```

## 📞 Support

Pour toute question ou problème, créez une issue sur GitHub.

## 📝 Licence

MIT License

---

Créé avec ❤️ en utilisant Flutter et Supabase
