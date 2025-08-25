import 'package:flutter/material.dart';
import '../models/car.dart';
import '../services/api_service.dart';

class CarDetailScreen extends StatefulWidget {
  final Car? car; // null for adding new car
  
  const CarDetailScreen({super.key, this.car});

  @override
  State<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends State<CarDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _priceController = TextEditingController();
  
  bool get isEditing => widget.car != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      // Pre-fill form for editing
      _nameController.text = widget.car!.name;
      _imageUrlController.text = widget.car!.imageUrl;
      _priceController.text = widget.car!.price.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(isEditing ? 'Edit Car' : 'Add Car'),
        actions: isEditing ? [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteCar,
          ),
        ] : null,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Car Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a car name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'Image URL',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an image URL';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Price',
                  border: OutlineInputBorder(),
                  prefixText: '\$',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a price';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveCar,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text(isEditing ? 'Update Car' : 'Add Car'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveCar() async {
    if (_formKey.currentState!.validate()) {
      final car = Car(
        id: isEditing ? widget.car!.id : DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        imageUrl: _imageUrlController.text,
        price: double.parse(_priceController.text),
        brand: isEditing ? widget.car!.brand : _nameController.text.split(' ')[0],
        year: isEditing ? widget.car!.year : DateTime.now().year,
        model: isEditing ? widget.car!.model : _nameController.text.split(' ').skip(1).join(' '),
        type: isEditing ? widget.car!.type : 'Sedan',
        mileage: isEditing ? widget.car!.mileage : 0,
        color: isEditing ? widget.car!.color : 'Black',
      );

      try {
        if (isEditing) {
          await ApiService.updateCar(car);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Car updated successfully!')),
            );
          }
        } else {
          await ApiService.addCar(car);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Car added successfully!')),
            );
          }
        }
        if (mounted) {
          Navigator.of(context).pop(true); // Return true to indicate success
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving car: $e')),
          );
        }
      }
    }
  }

  void _deleteCar() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Car'),
        content: const Text('Are you sure you want to delete this car?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ApiService.deleteCar(widget.car!.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Car deleted successfully!')),
          );
          Navigator.of(context).pop(true); // Return true to indicate success
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting car: $e')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageUrlController.dispose();
    _priceController.dispose();
    super.dispose();
  }
}
