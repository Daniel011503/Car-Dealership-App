import 'package:flutter/material.dart';
import '../models/car.dart';

class CarComparisonScreen extends StatefulWidget {
  final List<Car> cars;

  const CarComparisonScreen({Key? key, required this.cars}) : super(key: key);

  @override
  State<CarComparisonScreen> createState() => _CarComparisonScreenState();
}

class _CarComparisonScreenState extends State<CarComparisonScreen> {
  Car? car1;
  Car? car2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Vehicles'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Selection Area
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Theme.of(context).colorScheme.surface,
            child: Row(
              children: [
                Expanded(
                  child: _buildCarSelector(
                    'Select First Car',
                    car1,
                    (car) => setState(() => car1 = car),
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.compare_arrows,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildCarSelector(
                    'Select Second Car',
                    car2,
                    (car) => setState(() => car2 = car),
                  ),
                ),
              ],
            ),
          ),
          
          // Comparison Area
          Expanded(
            child: car1 != null && car2 != null
                ? _buildComparison()
                : _buildEmptyState(),
          ),
        ],
      ),
    );
  }

  Widget _buildCarSelector(String hint, Car? selectedCar, Function(Car?) onChanged) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            DropdownButtonFormField<Car>(
              value: selectedCar,
              hint: Text(hint),
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: widget.cars.map((car) {
                return DropdownMenuItem<Car>(
                  value: car,
                  child: Text(
                    '${car.brand} ${car.model} (${car.year})',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
            if (selectedCar != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  selectedCar.imageUrl,
                  height: 80,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 80,
                      color: Colors.grey[300],
                      child: const Icon(Icons.directions_car, size: 40),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.compare_arrows,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Select two vehicles to compare',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose vehicles from the dropdowns above',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparison() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildComparisonHeader(),
          const SizedBox(height: 16),
          _buildComparisonTable(),
          const SizedBox(height: 16),
          _buildRecommendation(),
        ],
      ),
    );
  }

  Widget _buildComparisonHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      car1!.imageUrl,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 120,
                          color: Colors.grey[300],
                          child: const Icon(Icons.directions_car, size: 60),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${car1!.brand} ${car1!.model}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    '${car1!.year}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            const Icon(Icons.compare, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      car2!.imageUrl,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 120,
                          color: Colors.grey[300],
                          child: const Icon(Icons.directions_car, size: 60),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${car2!.brand} ${car2!.model}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    '${car2!.year}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonTable() {
    final comparisons = [
      {'label': 'Price', 'car1': '\$${car1!.price.toStringAsFixed(0)}', 'car2': '\$${car2!.price.toStringAsFixed(0)}', 'winner': car1!.price < car2!.price ? 1 : 2},
      {'label': 'Year', 'car1': '${car1!.year}', 'car2': '${car2!.year}', 'winner': car1!.year > car2!.year ? 1 : 2},
      {'label': 'Mileage', 'car1': '${car1!.mileage.toStringAsFixed(0)} mi', 'car2': '${car2!.mileage.toStringAsFixed(0)} mi', 'winner': car1!.mileage < car2!.mileage ? 1 : 2},
      {'label': 'Brand', 'car1': car1!.brand, 'car2': car2!.brand, 'winner': 0},
      {'label': 'Type', 'car1': car1!.type, 'car2': car2!.type, 'winner': 0},
      {'label': 'Color', 'car1': car1!.color, 'car2': car2!.color, 'winner': 0},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detailed Comparison',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(2),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                  ),
                  children: [
                    _buildTableHeader('Feature'),
                    _buildTableHeader('${car1!.brand} ${car1!.model}'),
                    _buildTableHeader('${car2!.brand} ${car2!.model}'),
                  ],
                ),
                ...comparisons.map((comp) {
                  return TableRow(
                    children: [
                      _buildTableCell(comp['label'] as String),
                      _buildTableCell(
                        comp['car1'] as String,
                        isWinner: comp['winner'] == 1,
                      ),
                      _buildTableCell(
                        comp['car2'] as String,
                        isWinner: comp['winner'] == 2,
                      ),
                    ],
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildTableCell(String text, {bool isWinner = false}) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: isWinner
          ? BoxDecoration(
              color: Colors.green[50],
              border: Border.all(color: Colors.green[300]!),
            )
          : null,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: isWinner ? FontWeight.bold : FontWeight.normal,
          color: isWinner ? Colors.green[700] : null,
        ),
      ),
    );
  }

  Widget _buildRecommendation() {
    final car1Score = _calculateScore(car1!);
    final car2Score = _calculateScore(car2!);
    final winner = car1Score > car2Score ? car1! : car2!;
    final winnerScore = car1Score > car2Score ? car1Score : car2Score;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.recommend,
                  color: Colors.blue[600],
                ),
                const SizedBox(width: 8),
                const Text(
                  'AI Recommendation',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.emoji_events, color: Colors.amber[600]),
                      const SizedBox(width: 8),
                      Text(
                        'Winner: ${winner.brand} ${winner.model} (${winner.year})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Overall Score: ${winnerScore.toStringAsFixed(1)}/10',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getRecommendationReason(car1!, car2!, winner),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildScoreCard('${car1!.brand} ${car1!.model}', car1Score),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildScoreCard('${car2!.brand} ${car2!.model}', car2Score),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCard(String title, double score) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '${score.toStringAsFixed(1)}/10',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _getScoreColor(score),
            ),
          ),
        ],
      ),
    );
  }

  double _calculateScore(Car car) {
    final currentYear = DateTime.now().year;
    final age = currentYear - car.year;
    
    // Score components (out of 10)
    double ageScore = (10 - (age * 0.5)).clamp(0, 10);
    double mileageScore = (10 - (car.mileage / 20000)).clamp(0, 10);
    double priceScore = car.price < 50000 ? 8 : car.price < 80000 ? 6 : 4;
    
    return (ageScore + mileageScore + priceScore) / 3;
  }

  Color _getScoreColor(double score) {
    if (score >= 7) return Colors.green[600]!;
    if (score >= 5) return Colors.orange[600]!;
    return Colors.red[600]!;
  }

  String _getRecommendationReason(Car car1, Car car2, Car winner) {
    if (winner == car1) {
      if (car1.price < car2.price && car1.year >= car2.year) {
        return 'Better value with newer model year and lower price.';
      } else if (car1.mileage < car2.mileage) {
        return 'Lower mileage indicates better condition and longevity.';
      } else if (car1.year > car2.year) {
        return 'Newer model year with updated features and technology.';
      }
    } else {
      if (car2.price < car1.price && car2.year >= car1.year) {
        return 'Better value with newer model year and lower price.';
      } else if (car2.mileage < car1.mileage) {
        return 'Lower mileage indicates better condition and longevity.';
      } else if (car2.year > car1.year) {
        return 'Newer model year with updated features and technology.';
      }
    }
    return 'Overall better combination of price, age, and condition.';
  }
}
