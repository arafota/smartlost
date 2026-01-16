-- ============================================
-- SMART LOST & FOUND - Configuration Base de Données
-- Script SQL complet à exécuter dans Supabase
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
-- FIN DE LA CONFIGURATION DE LA TABLE
-- ============================================
