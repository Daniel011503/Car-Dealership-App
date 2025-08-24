class Car {
  final String id;
  final String name;
  final String imageUrl;
  final double price;

  Car({required this.id, required this.name, required this.imageUrl, required this.price});

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['id'],
      name: json['name'],
      imageUrl: json['imageUrl'],
      price: json['price'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imageUrl': imageUrl,
        'price': price,
      };
}
