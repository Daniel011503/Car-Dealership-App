import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/car_provider.dart';
import 'providers/theme_provider.dart';
import 'main.dart';

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isInitialized = false;
  String _initializationStatus = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      setState(() {
        _initializationStatus = 'Loading theme preferences...';
      });
      
      // Initialize theme first
      await context.read<ThemeProvider>().initTheme();
      
      setState(() {
        _initializationStatus = 'Loading favorites and settings...';
      });
      
      // Initialize car provider (loads favorites and data)
      await context.read<CarProvider>().initProvider();
      
      setState(() {
        _initializationStatus = 'Ready!';
        _isInitialized = true;
      });
      
      // Small delay to show "Ready!" message
      await Future.delayed(const Duration(milliseconds: 500));
      
    } catch (e) {
      setState(() {
        _initializationStatus = 'Initialization failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo/Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.car_rental,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 32),
              
              // App Title
              Text(
                'Dealer Inventory',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Professional Car Management',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
              ),
              
              const SizedBox(height: 48),
              
              // Loading indicator
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              
              // Status text
              Text(
                _initializationStatus,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Once initialized, show the main app
    return const CarListScreen();
  }
}
