# 🚀 Guide Complet de Configuration Supabase - Smart Lost & Found

## 📌 ÉTAPE 1: Créer un compte Supabase (5 minutes)

### 1.1 Inscription
1. Ouvrez votre navigateur et allez sur: **https://supabase.com**
2. Cliquez sur le bouton **"Start your project"** (en haut à droite)
3. Vous avez 3 options pour créer un compte:
   - **GitHub** (recommandé - plus rapide)
   - **Google**
   - **Email/Password**
4. Choisissez une méthode et créez votre compte
5. Confirmez votre email si nécessaire

### 1.2 Créer un nouveau projet
1. Une fois connecté, vous verrez le tableau de bord
2. Cliquez sur **"New Project"** (bouton vert)
3. Sélectionnez votre organisation (par défaut, il y en a une créée automatiquement)
4. Remplissez le formulaire:
   
   ```
   Name: smart-lost-found
   Database Password: [CHOISISSEZ UN MOT DE PASSE FORT - NOTEZ-LE!]
   Region: [Choisissez le plus proche - par exemple: Europe (Paris) ou US East]
   Pricing Plan: Free (gratuit)
   ```

5. Cliquez sur **"Create new project"**
6. ⏳ **ATTENDEZ 2-3 MINUTES** - Une barre de progression apparaît
7. ✅ Quand c'est prêt, vous verrez le tableau de bord du projet

---

## 📌 ÉTAPE 2: Obtenir vos identifiants (2 minutes)

### 2.1 Trouver l'URL et la clé API
1. Dans votre projet, regardez la **barre latérale gauche**
2. Cliquez sur l'icône **⚙️ Settings** (tout en bas)
3. Dans le menu Settings, cliquez sur **API**
4. Vous verrez une page avec plusieurs informations

### 2.2 Copier les credentials
Vous avez besoin de 2 choses:

**1. Project URL:**
```
Section: "Project URL"
Exemple: https://abcdefghijklmnop.supabase.co
```
👉 Cliquez sur l'icône de copie à droite

**2. anon public key:**
```
Section: "Project API keys"
Cherchez la clé nommée: "anon public"
C'est une LONGUE chaîne qui commence par: eyJ...
```
👉 Cliquez sur l'icône de copie à droite

⚠️ **NE COPIEZ PAS** la clé "service_role" - elle est secrète!

### 2.3 Configurer votre application Flutter
1. Ouvrez votre projet dans VS Code
2. Allez dans: `lib/config/supabase_config.dart`
3. **REMPLACEZ** les lignes 7-8:

**AVANT:**
```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL_HERE';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY_HERE';
```

**APRÈS:** (avec VOS vraies valeurs)
```dart
static const String supabaseUrl = 'https://abcdefghijklmnop.supabase.co';
static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJl...';
```

4. **Sauvegardez** le fichier (Ctrl+S)

✅ Configuration de l'app terminée!

---

## 📌 ÉTAPE 3: Créer la base de données (5 minutes)

### 3.1 Ouvrir l'éditeur SQL
1. Dans Supabase, regardez la **barre latérale gauche**
2. Cliquez sur l'icône **🗄️ SQL Editor**
3. Vous verrez une page avec des exemples de requêtes
4. Cliquez sur **"New query"** (bouton en haut à droite)

### 3.2 Script SQL complet à exécuter

Copiez-collez **TOUT** ce script dans l'éditeur:

```sql
-- ============================================
-- SMART LOST & FOUND - Configuration Base de Données
-- ============================================

-- 1. CRÉER LA TABLE OBJECTS
-- Cette table stocke tous les objets perdus et trouvés
CREATE TABLE IF NOT EXISTS objects (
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

-- 2. ACTIVER ROW LEVEL SECURITY (RLS)
-- Cela sécurise vos données
ALTER TABLE objects ENABLE ROW LEVEL SECURITY;

-- 3. CRÉER LES POLITIQUES DE SÉCURITÉ (RLS Policies)

-- Politique 1: Tout le monde peut VOIR les objets (lecture publique)
CREATE POLICY "Tout le monde peut voir les objets"
  ON objects FOR SELECT
  USING (true);

-- Politique 2: Les utilisateurs connectés peuvent CRÉER des objets
CREATE POLICY "Les utilisateurs peuvent créer des objets"
  ON objects FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Politique 3: Les utilisateurs peuvent MODIFIER leurs propres objets
CREATE POLICY "Les utilisateurs peuvent modifier leurs objets"
  ON objects FOR UPDATE
  USING (auth.uid() = user_id);

-- Politique 4: Les utilisateurs peuvent SUPPRIMER leurs propres objets
CREATE POLICY "Les utilisateurs peuvent supprimer leurs objets"
  ON objects FOR DELETE
  USING (auth.uid() = user_id);

-- 4. CRÉER DES INDEX POUR LA PERFORMANCE
-- Ces index accélèrent les recherches

CREATE INDEX IF NOT EXISTS idx_objects_status 
  ON objects(status);

CREATE INDEX IF NOT EXISTS idx_objects_category 
  ON objects(category);

CREATE INDEX IF NOT EXISTS idx_objects_location 
  ON objects(location);

CREATE INDEX IF NOT EXISTS idx_objects_date 
  ON objects(date DESC);

CREATE INDEX IF NOT EXISTS idx_objects_user_id 
  ON objects(user_id);

CREATE INDEX IF NOT EXISTS idx_objects_created_at 
  ON objects(created_at DESC);

-- 5. CRÉER UNE FONCTION TRIGGER POUR METTRE À JOUR updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 6. CRÉER LE TRIGGER
CREATE TRIGGER update_objects_updated_at
  BEFORE UPDATE ON objects
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- FIN DE LA CONFIGURATION
-- ============================================
```

### 3.3 Exécuter le script
1. Une fois le script copié dans l'éditeur SQL
2. Cliquez sur **"RUN"** (bouton en bas à droite) ou appuyez sur **Ctrl+Enter**
3. Vous devriez voir des messages de succès en vert:
   ```
   Success. No rows returned
   ```
4. Si vous voyez des erreurs en rouge, vérifiez que vous avez copié TOUT le script

### 3.4 Vérifier que la table est créée
1. Dans la barre latérale gauche, cliquez sur **🗂️ Table Editor**
2. Vous devriez voir une table nommée **"objects"**
3. Cliquez dessus pour voir sa structure
4. ✅ La table a 11 colonnes: id, title, description, category, location, date, status, image_url, user_id, created_at, updated_at

---

## 📌 ÉTAPE 4: Configurer le stockage d'images (3 minutes)

### 4.1 Créer le bucket de stockage
1. Dans la barre latérale gauche, cliquez sur **📦 Storage**
2. Cliquez sur **"Create a new bucket"** (bouton vert)
3. Remplissez le formulaire:
   ```
   Name: object-images
   Public bucket: ✅ COCHEZ CETTE CASE (très important!)
   File size limit: 50 MB (par défaut)
   Allowed MIME types: (laissez vide pour accepter tous les types)
   ```
4. Cliquez sur **"Create bucket"**
5. ✅ Vous devriez voir votre bucket "object-images" dans la liste

### 4.2 Configurer les politiques de stockage

Maintenant, retournez dans **SQL Editor** et exécutez ce script:

```sql
-- ============================================
-- POLITIQUES DE STOCKAGE POUR LES IMAGES
-- ============================================

-- Politique 1: Tout le monde peut VOIR les images
CREATE POLICY "Tout le monde peut voir les images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'object-images');

-- Politique 2: Utilisateurs authentifiés peuvent UPLOADER des images
CREATE POLICY "Utilisateurs authentifiés peuvent uploader des images"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'object-images' 
    AND auth.role() = 'authenticated'
  );

-- Politique 3: Utilisateurs peuvent SUPPRIMER leurs propres images
CREATE POLICY "Utilisateurs peuvent supprimer leurs images"
  ON storage.objects FOR DELETE
  USING (
    bucket_id = 'object-images' 
    AND auth.uid() = owner
  );

-- ============================================
-- FIN DES POLITIQUES DE STOCKAGE
-- ============================================
```

1. Copiez ce script
2. **"New query"** dans SQL Editor
3. Collez le script
4. Cliquez sur **"RUN"**
5. ✅ Vous devriez voir "Success. No rows returned"

---

## 📌 ÉTAPE 5: Configuration de l'authentification (Optionnel mais recommandé)

### 5.1 Configurer l'email pour la confirmation
1. Dans la barre latérale, cliquez sur **🔐 Authentication**
2. Cliquez sur **Providers**
3. Cliquez sur **Email**
4. Vous pouvez activer/désactiver:
   - **Confirm email**: Si coché, les utilisateurs doivent confirmer leur email
   - **Secure email change**: Si coché, changement d'email nécessite confirmation
   
   👉 Pour le développement, vous pouvez **DÉCOCHER "Confirm email"** pour tester plus facilement

5. Cliquez sur **Save**

---

## 📌 ÉTAPE 6: Tester la configuration (2 minutes)

### 6.1 Vérifier la table dans Table Editor
1. Allez dans **🗂️ Table Editor**
2. Cliquez sur la table **objects**
3. Essayez d'ajouter une ligne manuellement (bouton "Insert row")
4. Remplissez:
   ```
   title: "Test"
   description: "Objet de test"
   category: "electronics"
   location: "Bureau"
   date: 2026-01-15 12:00:00
   status: "lost"
   ```
5. Cliquez sur **Save**
6. Si ça marche, ✅ votre table est bien configurée!
7. Vous pouvez supprimer cette ligne de test

### 6.2 Vérifier le bucket
1. Allez dans **📦 Storage**
2. Cliquez sur **object-images**
3. Essayez d'uploader un fichier de test
4. Si ça marche, ✅ votre stockage est bien configuré!

---

## 📌 RÉCAPITULATIF - Checklist finale

Cochez chaque étape:

- [ ] ✅ Compte Supabase créé
- [ ] ✅ Projet "smart-lost-found" créé
- [ ] ✅ URL et clé API copiées dans `supabase_config.dart`
- [ ] ✅ Table `objects` créée avec succès
- [ ] ✅ Politiques RLS créées (4 politiques)
- [ ] ✅ Index créés (6 index)
- [ ] ✅ Bucket `object-images` créé (PUBLIC)
- [ ] ✅ Politiques de stockage créées (3 politiques)
- [ ] ✅ Configuration email (optionnel)

---

## 📌 LANCER L'APPLICATION

Maintenant que tout est configuré:

```bash
cd c:\Users\arafe\OneDrive\Desktop\smartlost
flutter run
```

Choisissez votre appareil:
- **[1]** Chrome (web)
- **[2]** Windows (desktop)
- **[3]** Android emulator (si configuré)

Appuyez sur le numéro correspondant.

---

## 🐛 DÉPANNAGE

### Erreur: "Invalid project URL"
- Vérifiez que l'URL dans `supabase_config.dart` est exacte
- L'URL doit commencer par `https://`
- Pas d'espace avant ou après

### Erreur: "Invalid API key"
- Vérifiez que vous avez copié la clé `anon public` (pas `service_role`)
- La clé doit commencer par `eyJ`
- Copiez toute la clé (elle est très longue)

### Erreur lors de l'inscription
- Vérifiez que la table `objects` existe dans Table Editor
- Vérifiez que les 4 politiques RLS sont créées
- Allez dans Authentication > Policies pour vérifier

### Images ne s'uploadent pas
- Vérifiez que le bucket `object-images` existe
- Vérifiez qu'il est **PUBLIC** (case cochée)
- Vérifiez que les 3 politiques de stockage sont créées

### L'app ne compile pas
```bash
flutter clean
flutter pub get
flutter run
```

---

## 📞 Support Supabase

Si vous avez des problèmes avec Supabase:
- Documentation: https://supabase.com/docs
- Discord: https://discord.supabase.com
- GitHub Issues: https://github.com/supabase/supabase/issues

---

## ✅ C'EST TERMINÉ!

Votre application Smart Lost & Found est maintenant **100% fonctionnelle**! 🎉

Vous pouvez:
- Créer des comptes utilisateurs
- Déclarer des objets perdus/trouvés
- Uploader des photos
- Rechercher des objets
- Contacter les propriétaires
- Utiliser le mode sombre

**Bon développement! 🚀**
