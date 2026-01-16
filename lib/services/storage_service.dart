import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image/image.dart' as img;
import '../config/supabase_config.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final SupabaseClient _supabase = SupabaseConfig.client;
  static const String bucketName = 'object-images';
  final _uuid = const Uuid();

  // Upload image - accepts XFile for web compatibility
  Future<String?> uploadImageFromXFile(XFile imageFile) async {
    String step = 'initialisation';
    try {
      // Read image bytes
      step = 'lecture des octets (readAsBytes)';
      final imageBytes = await imageFile.readAsBytes();

      // Compress image
      step = 'compression de l\'image';
      final compressedImage = await _compressImageBytes(imageBytes);

      // Generate unique filename
      step = 'génération du nom de fichier';
      final fileExt = imageFile.name.split('.').last;
      final fileName = '${_uuid.v4()}.$fileExt';
      final filePath = fileName;

      // Upload to Supabase Storage
      step = 'téléchargement vers Supabase (uploadBinary)';
      await _supabase.storage.from(bucketName).uploadBinary(
            filePath,
            compressedImage,
            fileOptions: FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      // Get public URL
      step = 'récupération de l\'URL publique';
      final publicUrl =
          _supabase.storage.from(bucketName).getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      throw Exception('Erreur lors du téléchargement (étape: $step): $e');
    }
  }

  // Delete image
  Future<void> deleteImage(String imageUrl) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(imageUrl);
      final filePath = uri.pathSegments.last;

      await _supabase.storage.from(bucketName).remove([filePath]);
    } catch (e) {
      throw Exception('Erreur lors de la suppression de l\'image: $e');
    }
  }

  // Compress image from bytes
  Future<Uint8List> _compressImageBytes(Uint8List imageBytes) async {
    try {
      // Decode image
      final image = img.decodeImage(imageBytes);

      if (image == null) {
        throw Exception('Impossible de décoder l\'image');
      }

      // Resize if too large (max 1200px width)
      img.Image resized = image;
      if (image.width > 1200) {
        resized = img.copyResize(image, width: 1200);
      }

      // Compress
      final compressed = img.encodeJpg(resized, quality: 85);

      return Uint8List.fromList(compressed);
    } catch (e) {
      // If compression fails, return original
      return imageBytes;
    }
  }
}
