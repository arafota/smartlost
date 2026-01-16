-- ============================================
-- CORRECTIF FINAL DES POLITIQUES DE STOCKAGE
-- ============================================

-- 1. On repart à zéro
DROP POLICY IF EXISTS "Tout le monde peut voir les images" ON storage.objects;
DROP POLICY IF EXISTS "Utilisateurs authentifiés peuvent uploader des images" ON storage.objects;
DROP POLICY IF EXISTS "Utilisateurs peuvent supprimer leurs images" ON storage.objects;
DROP POLICY IF EXISTS "Lecture publique" ON storage.objects;
DROP POLICY IF EXISTS "Upload pour connectés" ON storage.objects;
DROP POLICY IF EXISTS "Update pour propriétaires" ON storage.objects;
DROP POLICY IF EXISTS "Suppression pour propriétaires" ON storage.objects;

-- 2. Autoriser la lecture publique
CREATE POLICY "Lecture publique"
ON storage.objects FOR SELECT
USING (bucket_id = 'object-images');

-- 3. Autoriser l'insertion pour les utilisateurs authentifiés
CREATE POLICY "Upload authentifié"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'object-images' 
  AND auth.role() = 'authenticated'
);

-- 4. Autoriser la mise à jour pour les utilisateurs authentifiés
CREATE POLICY "Update authentifié"
ON storage.objects FOR UPDATE
USING (
  bucket_id = 'object-images' 
  AND auth.role() = 'authenticated'
);

-- 5. Autoriser la suppression pour les utilisateurs authentifiés
CREATE POLICY "Delete authentifié"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'object-images' 
  AND auth.role() = 'authenticated'
);

-- RAPPEL: Allez dans Storage > object-images > Configuration
-- Assurez-vous que le bucket est "Public".
