import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/car_provider.dart';
import '../models/car.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dealership Analytics'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer<CarProvider>(
        builder: (context, carProvider, child) {
          final cars = carProvider.cars;
          
          if (cars.isEmpty) {
            return const Center(
              child: Text('No data available for analytics'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOverviewCards(cars),
                const SizedBox(height: 24),
                _buildBrandAnalysis(cars),
                const SizedBox(height: 24),
                _buildPriceAnalysis(cars),
                const SizedBox(height: 24),
                _buildYearAnalysis(cars),
                const SizedBox(height: 24),
                _buildInventoryHealth(cars),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewCards(List<Car> cars) {
    final totalInventory = cars.length;
    final avgPrice = cars.isNotEmpty 
        ? cars.map((c) => c.price).reduce((a, b) => a + b) / cars.length 
        : 0.0;
    final totalValue = cars.map((c) => c.price).fold(0.0, (a, b) => a + b);
    final uniqueBrands = cars.map((c) => c.brand).toSet().length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overview',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'Total Inventory',
                totalInventory.toString(),
                Icons.directions_car,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                'Unique Brands',
                uniqueBrands.toString(),
                Icons.business,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'Avg Price',
                '\$${avgPrice.toStringAsFixed(0)}',
                Icons.attach_money,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                'Total Value',
                '\$${totalValue.toStringAsFixed(0)}',
                Icons.account_balance_wallet,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandAnalysis(List<Car> cars) {
    final brandCounts = <String, int>{};
    final brandValues = <String, double>{};
    
    for (final car in cars) {
      brandCounts[car.brand] = (brandCounts[car.brand] ?? 0) + 1;
      brandValues[car.brand] = (brandValues[car.brand] ?? 0) + car.price;
    }

    final sortedBrands = brandCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Brand Distribution',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: sortedBrands.take(5).map((entry) {
                final percentage = (entry.value / cars.length * 100);
                final avgBrandPrice = brandValues[entry.key]! / entry.value;
                
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          entry.key,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.blue[400]!,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Avg: \$${avgBrandPrice.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceAnalysis(List<Car> cars) {
    final prices = cars.map((c) => c.price).toList()..sort();
    final ranges = {
      'Under \$30K': prices.where((p) => p < 30000).length,
      '\$30K-50K': prices.where((p) => p >= 30000 && p < 50000).length,
      '\$50K-80K': prices.where((p) => p >= 50000 && p < 80000).length,
      'Over \$80K': prices.where((p) => p >= 80000).length,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Price Distribution',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: ranges.entries.map((entry) {
                final percentage = cars.isNotEmpty ? (entry.value / cars.length * 100) : 0.0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          entry.key,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.green[400]!,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildYearAnalysis(List<Car> cars) {
    final currentYear = DateTime.now().year;
    final ages = cars.map((c) => currentYear - c.year).toList();
    final avgAge = ages.isNotEmpty ? ages.reduce((a, b) => a + b) / ages.length : 0.0;
    final newestCar = cars.isNotEmpty ? cars.reduce((a, b) => a.year > b.year ? a : b) : null;
    final oldestCar = cars.isNotEmpty ? cars.reduce((a, b) => a.year < b.year ? a : b) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Inventory Age Analysis',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'Average Age',
                '${avgAge.toStringAsFixed(1)} years',
                Icons.calendar_today,
                Colors.indigo,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                'Newest Vehicle',
                newestCar != null ? '${newestCar.year}' : 'N/A',
                Icons.new_releases,
                Colors.teal,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInventoryHealth(List<Car> cars) {
    final currentYear = DateTime.now().year;
    final newCars = cars.where((c) => currentYear - c.year <= 2).length;
    final recentCars = cars.where((c) => currentYear - c.year <= 5 && currentYear - c.year > 2).length;
    final matureCars = cars.where((c) => currentYear - c.year > 5).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Inventory Health Score',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildHealthMetric('New (0-2 years)', newCars, cars.length, Colors.green),
                _buildHealthMetric('Recent (3-5 years)', recentCars, cars.length, Colors.orange),
                _buildHealthMetric('Mature (5+ years)', matureCars, cars.length, Colors.red),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getHealthColor(newCars, cars.length).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _getHealthColor(newCars, cars.length)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _getHealthIcon(newCars, cars.length),
                        color: _getHealthColor(newCars, cars.length),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _getHealthMessage(newCars, cars.length),
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: _getHealthColor(newCars, cars.length),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHealthMetric(String label, int count, int total, Color color) {
    final percentage = total > 0 ? (count / total * 100) : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label),
          ),
          Expanded(
            flex: 3,
            child: LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(width: 8),
          Text('$count (${percentage.toStringAsFixed(1)}%)'),
        ],
      ),
    );
  }

  Color _getHealthColor(int newCars, int total) {
    final percentage = total > 0 ? (newCars / total * 100) : 0.0;
    if (percentage >= 50) return Colors.green;
    if (percentage >= 30) return Colors.orange;
    return Colors.red;
  }

  IconData _getHealthIcon(int newCars, int total) {
    final percentage = total > 0 ? (newCars / total * 100) : 0.0;
    if (percentage >= 50) return Icons.trending_up;
    if (percentage >= 30) return Icons.trending_flat;
    return Icons.trending_down;
  }

  String _getHealthMessage(int newCars, int total) {
    final percentage = total > 0 ? (newCars / total * 100) : 0.0;
    if (percentage >= 50) return 'Excellent: Fresh inventory with strong market appeal';
    if (percentage >= 30) return 'Good: Balanced inventory, consider refreshing older stock';
    return 'Attention: High percentage of mature inventory, refresh recommended';
  }
}
