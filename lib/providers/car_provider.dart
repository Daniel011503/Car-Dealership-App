import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/car.dart';
import '../services/api_service.dart';

class CarProvider with ChangeNotifier {
  List<Car> _cars = [];
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _apiStatus;
  String _searchQuery = '';
  String _sortBy = 'name';
  bool _sortAscending = true;
  List<String> _favoriteIds = [];
  SharedPreferences? _prefs;

  // Getters
  List<Car> get cars => _cars;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get apiStatus => _apiStatus;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;
  List<String> get favoriteIds => _favoriteIds;

  // Filtered and sorted cars
  List<Car> get filteredCars {
    var filtered = _cars.where((car) {
      return car.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    // Sort cars
    filtered.sort((a, b) {
      int comparison;
      if (_sortBy == 'name') {
        comparison = a.name.compareTo(b.name);
      } else {
        comparison = a.price.compareTo(b.price);
      }
      return _sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  // Statistics
  Map<String, dynamic> get statistics {
    if (_cars.isEmpty) {
      return {
        'total': 0,
        'average': 0.0,
        'min': 0.0,
        'max': 0.0,
        'favorites': 0,
      };
    }

    final prices = _cars.map((c) => c.price).toList();
    return {
      'total': _cars.length,
      'average': prices.reduce((a, b) => a + b) / prices.length,
      'min': prices.reduce((a, b) => a < b ? a : b),
      'max': prices.reduce((a, b) => a > b ? a : b),
      'favorites': _favoriteIds.length,
    };
  }

  // Initialize provider (load saved data)
  Future<void> initProvider() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadFavorites();
      await _loadSortPreferences();
      await loadCars();
      print('✅ CarProvider initialized successfully');
    } catch (e) {
      print('❌ CarProvider initialization failed: $e');
      // Continue with defaults if initialization fails
      await loadCars();
    }
  }

  // Load favorites from storage
  Future<void> _loadFavorites() async {
    final favorites = _prefs?.getStringList('favorite_cars') ?? [];
    _favoriteIds = favorites;
    print('📱 Loaded ${favorites.length} favorites: $favorites');
    notifyListeners();
  }

  // Save favorites to storage
  Future<void> _saveFavorites() async {
    await _prefs?.setStringList('favorite_cars', _favoriteIds);
    print('💾 Saved ${_favoriteIds.length} favorites: $_favoriteIds');
  }

  // Load sort preferences
  Future<void> _loadSortPreferences() async {
    _sortBy = _prefs?.getString('sort_by') ?? 'name';
    _sortAscending = _prefs?.getBool('sort_ascending') ?? true;
    notifyListeners();
  }

  // Save sort preferences
  Future<void> _saveSortPreferences() async {
    await _prefs?.setString('sort_by', _sortBy);
    await _prefs?.setBool('sort_ascending', _sortAscending);
  }

  // Load cars from API
  Future<void> loadCars() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cars = await ApiService.getCars();
      await _checkApiStatus();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check API status
  Future<void> _checkApiStatus() async {
    try {
      _apiStatus = await ApiService.getApiStatus();
      notifyListeners();
    } catch (e) {
      print('Failed to check API status: $e');
    }
  }

  // Add car
  Future<void> addCar(Car car) async {
    try {
      final newCar = await ApiService.addCar(car);
      _cars.add(newCar);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Update car
  Future<void> updateCar(Car updatedCar) async {
    try {
      await ApiService.updateCar(updatedCar);
      final index = _cars.indexWhere((car) => car.id == updatedCar.id);
      if (index != -1) {
        _cars[index] = updatedCar;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Delete car
  Future<void> deleteCar(String id) async {
    try {
      await ApiService.deleteCar(id);
      _cars.removeWhere((car) => car.id == id);
      _favoriteIds.remove(id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Search functionality
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Sort functionality
  void setSortBy(String sortBy) {
    if (_sortBy == sortBy) {
      _sortAscending = !_sortAscending;
    } else {
      _sortBy = sortBy;
      _sortAscending = true;
    }
    _saveSortPreferences(); // Save to storage
    notifyListeners();
  }

  // Favorites functionality
  Future<void> toggleFavorite(String carId) async {
    if (_favoriteIds.contains(carId)) {
      _favoriteIds.remove(carId);
    } else {
      _favoriteIds.add(carId);
    }
    await _saveFavorites(); // Save to storage
    notifyListeners();
  }

  bool isFavorite(String carId) {
    return _favoriteIds.contains(carId);
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
