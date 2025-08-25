import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/car.dart';

class ApiService {
  // Using JSONPlaceholder as base URL (we'll adapt their posts to cars)
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String carsEndpoint = '/posts'; // We'll transform posts to cars
  
  // In-memory cache for demonstration (in real app, might use local storage)
  static List<Car> _carsCache = [];
  static bool _isInitialized = false;

  // READ - Get all cars
  static Future<List<Car>> getCars() async {
    try {
      // If cache is empty, load from API
      if (!_isInitialized) {
        await _loadInitialData();
      }
      
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 800));
      return List.from(_carsCache);
    } catch (e) {
      // Fallback to local data if API fails
      return _getFallbackData();
    }
  }

  // Load initial data from REST API
  static Future<void> _loadInitialData() async {
    try {
      print('🌐 Making REST API call to: $baseUrl$carsEndpoint');
      final response = await http.get(
        Uri.parse('$baseUrl$carsEndpoint'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      print('📡 API Response: ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        print('✅ Loaded ${jsonData.length} items from REST API');
        
        // Transform API data to cars (taking first 6 items)
        _carsCache = jsonData.take(6).map((item) {
          return _transformApiDataToCar(item);
        }).toList();
        
        print('🚗 Transformed to ${_carsCache.length} cars');
        _isInitialized = true;
      } else {
        throw Exception('Failed to load cars: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ API call failed: $e');
      print('🔄 Using fallback data');
      // If API fails, use fallback data
      _carsCache = _getFallbackData();
      _isInitialized = true;
    }
  }

  // Transform API post data to car data
  static Car _transformApiDataToCar(Map<String, dynamic> apiData) {
    final carBrands = ['Toyota Camry', 'Honda Accord', 'BMW 3 Series', 
                      'Mercedes C-Class', 'Audi A4', 'Ford Mustang'];
    final carPrices = [25000, 23000, 45000, 50000, 42000, 35000];
    final carImages = [
      'https://images.pexels.com/photos/358070/pexels-photo-358070.jpeg',
      'https://images.pexels.com/photos/119435/pexels-photo-119435.jpeg',
      'https://images.pexels.com/photos/170811/pexels-photo-170811.jpeg',
    ];
    
    final id = apiData['id'].toString();
    final index = (apiData['id'] - 1) % carBrands.length;
    
    return Car(
      id: id,
      name: carBrands[index],
      price: carPrices[index].toDouble(),
      imageUrl: carImages[index % carImages.length],
      brand: carBrands[index].split(' ')[0], // Extract brand from name
      year: (2020 + (index % 5)).toInt(), // Generate years 2020-2024
      model: carBrands[index].split(' ').skip(1).join(' '), // Extract model from name
      type: ['Sedan', 'SUV', 'Hatchback', 'Coupe', 'Truck'][index % 5],
      mileage: (10000 + (index * 5000)).toInt(),
      color: ['Black', 'White', 'Silver', 'Red', 'Blue'][index % 5],
    );
  }

  // CREATE - Add new car (simulate POST request)
  static Future<Car> addCar(Car car) async {
    try {
      print('🌐 POST request to: $baseUrl$carsEndpoint');
      final response = await http.post(
        Uri.parse('$baseUrl$carsEndpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'title': car.name,
          'body': 'Price: ${car.price}',
          'userId': 1,
        }),
      ).timeout(const Duration(seconds: 10));

      print('📡 POST Response: ${response.statusCode}');
      if (response.statusCode == 201) {
        print('✅ Car created via REST API');
        // API returned success, add to local cache
        final responseData = json.decode(response.body);
        final newCar = Car(
          id: responseData['id'].toString(),
          name: car.name,
          imageUrl: car.imageUrl,
          price: car.price,
          brand: car.brand,
          year: car.year,
          model: car.model,
          type: car.type,
          mileage: car.mileage,
          color: car.color,
        );
        _carsCache.add(newCar);
        return newCar;
      } else {
        throw Exception('Failed to create car: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ POST failed: $e');
      print('🔄 Adding to local cache');
      // Fallback: add to local cache with generated ID
      final newCar = Car(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: car.name,
        imageUrl: car.imageUrl,
        price: car.price,
        brand: car.brand,
        year: car.year,
        model: car.model,
        type: car.type,
        mileage: car.mileage,
        color: car.color,
      );
      _carsCache.add(newCar);
      return newCar;
    }
  }

  // UPDATE - Update existing car (simulate PUT request)
  static Future<Car> updateCar(Car updatedCar) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$carsEndpoint/${updatedCar.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'id': int.tryParse(updatedCar.id) ?? 1,
          'title': updatedCar.name,
          'body': 'Price: ${updatedCar.price}',
          'userId': 1,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // API returned success, update local cache
        final index = _carsCache.indexWhere((car) => car.id == updatedCar.id);
        if (index != -1) {
          _carsCache[index] = updatedCar;
        }
        return updatedCar;
      } else {
        throw Exception('Failed to update car: ${response.statusCode}');
      }
    } catch (e) {
      // Fallback: update local cache
      final index = _carsCache.indexWhere((car) => car.id == updatedCar.id);
      if (index != -1) {
        _carsCache[index] = updatedCar;
        return updatedCar;
      }
      throw Exception('Car not found');
    }
  }

  // DELETE - Delete car (simulate DELETE request)
  static Future<void> deleteCar(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$carsEndpoint/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // API returned success, remove from local cache
        _carsCache.removeWhere((car) => car.id == id);
      } else {
        throw Exception('Failed to delete car: ${response.statusCode}');
      }
    } catch (e) {
      // Fallback: remove from local cache
      _carsCache.removeWhere((car) => car.id == id);
    }
  }

  // Fallback data when API is unavailable
  static List<Car> _getFallbackData() {
    return [
      Car(
        id: '1',
        name: 'Toyota Camry',
        imageUrl: 'https://images.pexels.com/photos/358070/pexels-photo-358070.jpeg',
        price: 25000,
        brand: 'Toyota',
        year: 2023,
        model: 'Camry',
        type: 'Sedan',
        mileage: 15000,
        color: 'Silver',
      ),
      Car(
        id: '2',
        name: 'Honda Accord',
        imageUrl: 'https://images.pexels.com/photos/358070/pexels-photo-358070.jpeg',
        price: 23000,
        brand: 'Honda',
        year: 2022,
        model: 'Accord',
        type: 'Sedan',
        mileage: 25000,
        color: 'White',
      ),
      Car(
        id: '3',
        name: 'BMW 3 Series',
        imageUrl: 'https://images.pexels.com/photos/119435/pexels-photo-119435.jpeg',
        price: 45000,
        brand: 'BMW',
        year: 2024,
        model: '3 Series',
        type: 'Sedan',
        mileage: 8000,
        color: 'Black',
      ),
      Car(
        id: '4',
        name: 'Mercedes C-Class',
        imageUrl: 'https://images.pexels.com/photos/358070/pexels-photo-358070.jpeg',
        price: 50000,
        brand: 'Mercedes',
        year: 2024,
        model: 'C-Class',
        type: 'Sedan',
        mileage: 5000,
        color: 'Blue',
      ),
      Car(
        id: '5',
        name: 'Audi A4',
        imageUrl: 'https://images.pexels.com/photos/358070/pexels-photo-358070.jpeg',
        price: 42000,
        brand: 'Audi',
        year: 2023,
        model: 'A4',
        type: 'Sedan',
        mileage: 12000,
        color: 'Red',
      ),
      Car(
        id: '6',
        name: 'Ford Mustang',
        imageUrl: 'https://images.pexels.com/photos/358070/pexels-photo-358070.jpeg',
        price: 35000,
        brand: 'Ford',
        year: 2022,
        model: 'Mustang',
        type: 'Coupe',
        mileage: 18000,
        color: 'Yellow',
      ),
    ];
  }

  // Get API status for debugging
  static Future<Map<String, dynamic>> getApiStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$carsEndpoint/1'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      return {
        'connected': response.statusCode == 200,
        'status': 'connected',
        'statusCode': response.statusCode,
        'message': 'API is working',
      };
    } catch (e) {
      return {
        'connected': false,
        'status': 'error',
        'statusCode': 0,
        'message': 'API unavailable: $e',
      };
    }
  }
}
