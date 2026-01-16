import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/object_model.dart';
import '../services/object_service.dart';

class ObjectProvider with ChangeNotifier {
  final ObjectService _objectService = ObjectService();

  List<ObjectModel> _objects = [];
  List<ObjectModel> _filteredObjects = [];
  bool _isLoading = false;
  String? _errorMessage;
  ObjectStatus _selectedStatus = ObjectStatus.lost;
  ObjectCategory? _selectedCategory;
  String _searchQuery = '';
  RealtimeChannel? _subscription;

  List<ObjectModel> get objects => _filteredObjects;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ObjectStatus get selectedStatus => _selectedStatus;
  ObjectCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  ObjectProvider() {
    loadObjects();
    _subscribeToRealtime();
  }

  // Subscribe to real-time updates
  void _subscribeToRealtime() {
    _subscription = _objectService.subscribeToObjects((updatedObjects) {
      _objects = updatedObjects;
      _applyFilters();
    });
  }

  // Load all objects
  Future<void> loadObjects() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _objects = await _objectService.getAllObjects();
      _applyFilters();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load user's objects
  Future<void> loadUserObjects(String userId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _objects = await _objectService.getUserObjects(userId);
      _filteredObjects = _objects;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Set status filter
  void setStatusFilter(ObjectStatus status) {
    _selectedStatus = status;
    _applyFilters();
  }

  // Set category filter
  void setCategoryFilter(ObjectCategory? category) {
    _selectedCategory = category;
    _applyFilters();
  }

  // Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  // Clear filters
  void clearFilters() {
    _selectedCategory = null;
    _searchQuery = '';
    _applyFilters();
  }

  // Apply filters
  void _applyFilters() {
    _filteredObjects = _objects.where((object) {
      // Filter by status
      if (object.status != _selectedStatus) {
        return false;
      }

      // Filter by category
      if (_selectedCategory != null && object.category != _selectedCategory) {
        return false;
      }

      // Filter by search query
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final titleMatch = object.titre.toLowerCase().contains(query);
        final descMatch = object.description.toLowerCase().contains(query);
        final locationMatch = object.location.toLowerCase().contains(query);

        if (!titleMatch && !descMatch && !locationMatch) {
          return false;
        }
      }

      return true;
    }).toList();

    notifyListeners();
  }

  // Create object
  Future<bool> createObject(ObjectModel object) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _objectService.createObject(object);
      await loadObjects();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Update object
  Future<bool> updateObject(String objectId, ObjectModel object) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _objectService.updateObject(objectId, object);
      await loadObjects();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete object
  Future<bool> deleteObject(String objectId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _objectService.deleteObject(objectId);
      await loadObjects();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.unsubscribe();
    super.dispose();
  }
}
