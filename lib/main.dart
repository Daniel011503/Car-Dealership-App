import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/car.dart';
import 'services/api_service.dart';
import 'screens/car_detail.dart';
import 'screens/analytics_screen.dart';
import 'screens/car_comparison_screen.dart';
import 'providers/car_provider.dart';
import 'providers/theme_provider.dart';
import 'app_initializer.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CarProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Dealer Inventory',
          theme: themeProvider.themeData,
          home: const AppInitializer(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

class CarListScreen extends StatefulWidget {
  const CarListScreen({super.key});

  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Just set up the search listener
    _searchController.addListener(() {
      context.read<CarProvider>().setSearchQuery(_searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<CarProvider, ThemeProvider>(
      builder: (context, carProvider, themeProvider, child) {
        return Scaffold(
          drawer: _buildDrawer(context, carProvider),
          appBar: AppBar(
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            title: const Text('Dealer Inventory'),
            actions: [
              // Favorites button
              IconButton(
                icon: Badge(
                  isLabelVisible: carProvider.favoriteIds.isNotEmpty,
                  label: Text(carProvider.favoriteIds.length.toString()),
                  child: const Icon(Icons.favorite),
                ),
                onPressed: () => _showFavoritesDialog(carProvider),
                tooltip: 'View Favorites',
              ),
              // Theme Toggle
              IconButton(
                icon: Icon(themeProvider.isDarkMode 
                    ? Icons.light_mode 
                    : Icons.dark_mode),
                onPressed: () {
                  final wasDark = themeProvider.isDarkMode;
                  themeProvider.toggleTheme();
                  
                  // Show feedback
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        wasDark 
                            ? 'Switched to Light Mode' 
                            : 'Switched to Dark Mode',
                      ),
                      duration: const Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                tooltip: 'Toggle Theme',
              ),
              // API Status Indicator
              if (carProvider.apiStatus != null && carProvider.apiStatus!['connected'] != null)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: carProvider.apiStatus!['connected'] == true
                        ? Colors.green 
                        : Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        carProvider.apiStatus!['connected'] == true
                            ? Icons.cloud_done 
                            : Icons.cloud_off,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        carProvider.apiStatus!['connected'] == true ? 'Live API' : 'Mock Data',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  carProvider.setSortBy(value);
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'name',
                    child: Row(
                      children: [
                        Icon(Icons.sort_by_alpha),
                        SizedBox(width: 8),
                        Text('Sort by Name'),
                        if (carProvider.sortBy == 'name') 
                          Icon(carProvider.sortAscending ? Icons.arrow_upward : Icons.arrow_downward),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'price',
                    child: Row(
                      children: [
                        Icon(Icons.attach_money),
                        SizedBox(width: 8),
                        Text('Sort by Price'),
                        if (carProvider.sortBy == 'price') 
                          Icon(carProvider.sortAscending ? Icons.arrow_upward : Icons.arrow_downward),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search cars...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: carProvider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              carProvider.setSearchQuery('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              // Error Banner
              if (carProvider.error != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          carProvider.error!,
                          style: TextStyle(color: Colors.red.shade800),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close),
                        onPressed: carProvider.clearError,
                      ),
                    ],
                  ),
                ),
              // Statistics Card
              if (carProvider.searchQuery.isEmpty && !carProvider.isLoading)
                _buildStatisticsCard(carProvider.statistics),
              // Car List
              Expanded(
                child: _buildCarList(carProvider),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _navigateToDetail(null), // null for adding new car
            tooltip: 'Add Car',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildStatisticsCard(Map<String, dynamic> stats) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem('Total Cars', stats['total'].toString(), Icons.car_rental),
              _StatItem('Avg Price', '\$${stats['average'].toStringAsFixed(0)}', Icons.attach_money),
              _StatItem('Favorites', stats['favorites'].toString(), Icons.favorite),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCarList(CarProvider carProvider) {
    if (carProvider.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading cars...'),
          ],
        ),
      );
    }

    if (carProvider.cars.isEmpty && !carProvider.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.car_rental, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No cars found.'),
          ],
        ),
      );
    }

    final filteredCars = carProvider.filteredCars;

    if (filteredCars.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No cars match your search.'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => carProvider.loadCars(),
      child: ListView.builder(
        itemCount: filteredCars.length,
        itemBuilder: (context, index) {
          final car = filteredCars[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  car.imageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[300],
                      child: Icon(Icons.car_rental, color: Colors.grey[600]),
                    );
                  },
                ),
              ),
              title: Text(
                car.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Price: \$${car.price.toStringAsFixed(0)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      carProvider.isFavorite(car.id) 
                          ? Icons.favorite 
                          : Icons.favorite_border,
                      color: carProvider.isFavorite(car.id) 
                          ? Colors.red 
                          : null,
                    ),
                    onPressed: () {
                      final wasFavorite = carProvider.isFavorite(car.id);
                      carProvider.toggleFavorite(car.id);
                      
                      // Show feedback
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            wasFavorite 
                                ? '${car.name} removed from favorites' 
                                : '${car.name} added to favorites',
                          ),
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                          action: SnackBarAction(
                            label: 'Undo',
                            onPressed: () {
                              carProvider.toggleFavorite(car.id);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _navigateToDetail(car),
                  ),
                  const Icon(Icons.arrow_forward_ios),
                ],
              ),
              onTap: () => _showCarDetails(car),
            ),
          );
        },
      ),
    );
  }

  void _showCarDetails(Car car) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(car.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(
              car.imageUrl,
              height: 200,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.car_rental, size: 100);
              },
            ),
            const SizedBox(height: 16),
            Text('Price: \$${car.price.toStringAsFixed(0)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showFavoritesDialog(CarProvider carProvider) {
    final favoriteCars = carProvider.cars
        .where((car) => carProvider.isFavorite(car.id))
        .toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.favorite, color: Colors.red),
            const SizedBox(width: 8),
            Text('Favorite Cars (${favoriteCars.length})'),
          ],
        ),
        content: favoriteCars.isEmpty
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No favorite cars yet.\nTap the heart icon to add favorites!'),
                ],
              )
            : SizedBox(
                width: double.maxFinite,
                height: 300,
                child: ListView.builder(
                  itemCount: favoriteCars.length,
                  itemBuilder: (context, index) {
                    final car = favoriteCars[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          car.imageUrl,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 40,
                              height: 40,
                              color: Colors.grey[300],
                              child: Icon(Icons.car_rental, size: 20),
                            );
                          },
                        ),
                      ),
                      title: Text(car.name, style: const TextStyle(fontSize: 14)),
                      subtitle: Text('\$${car.price.toStringAsFixed(0)}', 
                                   style: const TextStyle(fontSize: 12)),
                      trailing: IconButton(
                        icon: const Icon(Icons.favorite, color: Colors.red),
                        onPressed: () {
                          carProvider.toggleFavorite(car.id);
                          Navigator.of(context).pop();
                          _showFavoritesDialog(carProvider); // Refresh dialog
                        },
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        _showCarDetails(car);
                      },
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(Car? car) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => CarDetailScreen(car: car),
      ),
    );
    
    // Refresh the list if a car was added/updated/deleted
    if (result == true) {
      context.read<CarProvider>().loadCars();
    }
  }

  Widget _buildDrawer(BuildContext context, CarProvider carProvider) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withOpacity(0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.directions_car,
                  size: 48,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Dealer Inventory',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${carProvider.cars.length} vehicles in stock',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.analytics),
            title: const Text('Analytics Dashboard'),
            subtitle: const Text('View business insights'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AnalyticsScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.compare),
            title: const Text('Compare Vehicles'),
            subtitle: const Text('Side-by-side comparison'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CarComparisonScreen(cars: carProvider.cars),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Favorites'),
            subtitle: Text('${carProvider.favoriteIds.length} items'),
            onTap: () {
              Navigator.pop(context);
              _showFavoritesDialog(carProvider);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              _showSettingsDialog();
            },
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              Icons.info_outline,
              color: Theme.of(context).primaryColor,
            ),
            title: const Text('About'),
            subtitle: const Text('Version 1.0.0'),
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog();
            },
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.palette),
              title: Text('Theme'),
              subtitle: Text('Use the toggle in the app bar'),
            ),
            ListTile(
              leading: Icon(Icons.cloud),
              title: Text('API Status'),
              subtitle: Text('Shown in the app bar'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Dealer Inventory'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Professional Flutter Demo App',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Features:'),
            Text('• Full CRUD operations'),
            Text('• REST API integration'),
            Text('• Advanced analytics'),
            Text('• Vehicle comparison'),
            Text('• Dark/Light themes'),
            Text('• State management with Provider'),
            SizedBox(height: 8),
            Text(
              'Built for interview demonstration',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

// Helper widget for statistics
class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Theme.of(context).primaryColor),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
