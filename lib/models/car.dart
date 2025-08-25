class Car {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  final String brand;
  final int year;
  final String model;
  final String type;
  final int mileage;
  final String color;

  Car({
    required this.id, 
    required this.name, 
    required this.imageUrl, 
    required this.price,
    required this.brand,
    required this.year,
    required this.model,
    required this.type,
    required this.mileage,
    required this.color,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['id'],
      name: json['name'],
      imageUrl: json['imageUrl'],
      price: json['price'].toDouble(),
      brand: json['brand'] ?? _extractBrand(json['name']),
      year: json['year'] ?? _extractYear(json['name']),
      model: json['model'] ?? _extractModel(json['name']),
      type: json['type'] ?? 'Sedan',
      mileage: json['mileage'] ?? _generateMileage(json['year']),
      color: json['color'] ?? 'Black',
    );
  }

  static String _extractBrand(String name) {
    final brands = ['Toyota', 'Honda', 'Ford', 'BMW', 'Mercedes', 'Audi', 'Lexus', 'Nissan', 'Hyundai', 'Kia'];
    for (final brand in brands) {
      if (name.toLowerCase().contains(brand.toLowerCase())) {
        return brand;
      }
    }
    return 'Toyota'; // Default
  }

  static int _extractYear(String name) {
    final yearRegex = RegExp(r'(19|20)\d{2}');
    final match = yearRegex.firstMatch(name);
    if (match != null) {
      return int.parse(match.group(0)!);
    }
    return DateTime.now().year - (1 + (name.hashCode % 10).abs()); // Generate realistic year
  }

  static String _extractModel(String name) {
    final parts = name.split(' ');
    if (parts.length > 1) {
      return parts.sublist(1).join(' ');
    }
    return 'Model';
  }

  static int _generateMileage(int? year) {
    if (year == null) return 50000;
    final currentYear = DateTime.now().year;
    final age = currentYear - year;
    return (age * 12000) + (age * 5000 * (0.5 - (age.hashCode % 100) / 100)).round();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imageUrl': imageUrl,
        'price': price,
        'brand': brand,
        'year': year,
        'model': model,
        'type': type,
        'mileage': mileage,
        'color': color,
      };
}
