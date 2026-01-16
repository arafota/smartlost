import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/object_model.dart';

class ObjectService {
  final SupabaseClient _supabase = SupabaseConfig.client;
  static const String tableName = 'objects';

  // Create new object
  Future<ObjectModel> createObject(ObjectModel object) async {
    try {
      final data = object.toJson();
      data['created_at'] = DateTime.now().toIso8601String();
      data['updated_at'] = DateTime.now().toIso8601String();

      final response =
          await _supabase.from(tableName).insert(data).select().single();

      return ObjectModel.fromJson(response);
    } catch (e) {
      throw Exception('Erreur lors de la création de l\'objet: $e');
    }
  }

  // Get all objects
  Future<List<ObjectModel>> getAllObjects() async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => ObjectModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des objets: $e');
    }
  }

  // Get objects by status (lost or found)
  Future<List<ObjectModel>> getObjectsByStatus(ObjectStatus status) async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .eq('status', status.value)
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => ObjectModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des objets: $e');
    }
  }

  // Get user's objects
  Future<List<ObjectModel>> getUserObjects(String userId) async {
    try {
      final response = await _supabase
          .from(tableName)
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => ObjectModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception(
          'Erreur lors de la récupération des objets de l\'utilisateur: $e');
    }
  }

  // Search objects
  Future<List<ObjectModel>> searchObjects({
    String? searchQuery,
    ObjectCategory? category,
    String? location,
    ObjectStatus? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      var query = _supabase.from(tableName).select();

      // Filter by status
      if (status != null) {
        query = query.eq('status', status.value);
      }

      // Filter by category
      if (category != null) {
        query = query.eq('category', category.value);
      }

      // Filter by location (case insensitive search)
      if (location != null && location.isNotEmpty) {
        query = query.ilike('location', '%$location%');
      }

      // Search in title and description
      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query
            .or('title.ilike.%$searchQuery%,description.ilike.%$searchQuery%');
      }

      // Filter by date range
      if (startDate != null) {
        query = query.gte('date', startDate.toIso8601String());
      }
      if (endDate != null) {
        query = query.lte('date', endDate.toIso8601String());
      }

      final response = await query.order('created_at', ascending: false);

      return (response as List)
          .map((item) => ObjectModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors de la recherche: $e');
    }
  }

  // Update object
  Future<ObjectModel> updateObject(String objectId, ObjectModel object) async {
    try {
      final data = object.toJson();
      data['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from(tableName)
          .update(data)
          .eq('id', objectId)
          .select()
          .single();

      return ObjectModel.fromJson(response);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de l\'objet: $e');
    }
  }

  // Delete object
  Future<void> deleteObject(String objectId) async {
    try {
      await _supabase.from(tableName).delete().eq('id', objectId);
    } catch (e) {
      throw Exception('Erreur lors de la suppression de l\'objet: $e');
    }
  }

  // Get single object by ID
  Future<ObjectModel> getObjectById(String objectId) async {
    try {
      final response =
          await _supabase.from(tableName).select().eq('id', objectId).single();

      return ObjectModel.fromJson(response);
    } catch (e) {
      throw Exception('Erreur lors de la récupération de l\'objet: $e');
    }
  }

  // Subscribe to real-time changes
  RealtimeChannel subscribeToObjects(Function(List<ObjectModel>) onData) {
    final channel = _supabase
        .channel('objects-channel')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: tableName,
          callback: (payload) async {
            // Refresh data when any change occurs
            final objects = await getAllObjects();
            onData(objects);
          },
        )
        .subscribe();

    return channel;
  }
}
