import 'package:flutter/material.dart';
import '../models/calculation_result.dart';
import 'calculators/roll_length_screen.dart';
import 'calculators/roll_diameter_screen.dart';
import 'calculators/weight_from_diameter_screen.dart';
import 'calculators/weight_from_length_screen.dart';
import 'calculators/gsm_calculator_screen.dart';
import 'calculators/sheet_count_screen.dart';
import 'batch_calculator_screen.dart';
import 'history_screen.dart';
import 'materials_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    _HomePage(),
    BatchCalculatorScreen(),
    HistoryScreen(),
    MaterialsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Calculators',
          ),
          NavigationDestination(
            icon: Icon(Icons.table_chart_outlined),
            selectedIcon: Icon(Icons.table_chart),
            label: 'Batch',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Materials',
          ),
        ],
      ),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 900;

    return Scaffold(
      backgroundColor: isWeb ? const Color(0xFFF5F5F5) : Colors.white,
      appBar: AppBar(
        title: const Text(
          'Roll Master',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: isWeb ? 1200 : double.infinity),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isWeb ? 32 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Professional Reel Calculator',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF009688),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select a calculator to get started',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  SizedBox(height: isWeb ? 32 : 24),
                  _buildCalculatorGrid(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalculatorGrid(BuildContext context) {
    final calculators = [
      _CalculatorCard(
        type: CalculatorType.rollLength,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RollLengthScreen()),
        ),
      ),
      _CalculatorCard(
        type: CalculatorType.rollDiameter,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RollDiameterScreen()),
        ),
      ),
      _CalculatorCard(
        type: CalculatorType.weightFromDiameter,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const WeightFromDiameterScreen()),
        ),
      ),
      _CalculatorCard(
        type: CalculatorType.weightFromLength,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const WeightFromLengthScreen()),
        ),
      ),
      _CalculatorCard(
        type: CalculatorType.gsm,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GSMCalculatorScreen()),
        ),
      ),
      _CalculatorCard(
        type: CalculatorType.sheetCount,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SheetCountScreen()),
        ),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: calculators.length,
      itemBuilder: (context, index) => calculators[index],
    );
  }
}

class _CalculatorCard extends StatelessWidget {
  final CalculatorType type;
  final VoidCallback onTap;

  const _CalculatorCard({
    required this.type,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: const Color(0xFF009688).withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        hoverColor: const Color(0xFF009688).withOpacity(0.05),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.grey[200]!,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF009688).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  type.icon,
                  style: const TextStyle(fontSize: 32),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                type.displayName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF009688),
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                type.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                      fontSize: 11,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
