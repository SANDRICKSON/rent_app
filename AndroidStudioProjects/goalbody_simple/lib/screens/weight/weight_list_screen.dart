import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../providers/app_providers.dart';
import '../../models/weight.dart';
import 'add_weight_screen.dart';
import 'weight_chart_screen.dart';

class WeightListScreen extends ConsumerStatefulWidget {
  const WeightListScreen({super.key});

  @override
  ConsumerState<WeightListScreen> createState() => _WeightListScreenState();
}

class _WeightListScreenState extends ConsumerState<WeightListScreen> {
  bool _isLoading = false;

  Future<void> _deleteWeight(String weightId) async {
    final weightsBox = Hive.box<Weight>('weights');
    final weightIndex = weightsBox.values.toList().indexWhere((w) => w.id == weightId);
    
    if (weightIndex != -1) {
      await weightsBox.deleteAt(weightIndex);
      ref.invalidate(weightsProvider);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ჩანაწერი წაიშალა'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _viewChart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const WeightChartScreen(),
      ),
    );
  }

  Future<void> _addWeight() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddWeightScreen(),
      ),
    );

    if (result == true) {
      ref.invalidate(weightsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final weights = ref.watch(weightsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('წონის მონიტორინგი'),
        centerTitle: true,
        actions: [
           IconButton(
                icon: Icon(
                  ref.watch(themeModeProvider) == ThemeMode.dark
                      ? Icons.dark_mode
                      : Icons.light_mode,
                ),
                onPressed: () async {
                  final current = ref.read(themeModeProvider);
                  final notifier = ref.read(themeModeProvider.notifier);

                  
                  final newMode = current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
                  notifier.state = newMode;

                
                  final sharedPrefs = ref.read(sharedPrefsServiceProvider);
                  await sharedPrefs.saveThemeMode(newMode == ThemeMode.dark ? 'dark' : 'light');
                },
              ),
          IconButton(
            icon: const Icon(Icons.show_chart),
            onPressed: _viewChart,
            tooltip: 'გრაფიკის ნახვა',
          ),
         
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            'სულ ჩანაწერი',
                            '${weights.length}',
                            Icons.list,
                            Colors.blue,
                          ),
                          _buildStatItem(
                            'ბოლო წონა',
                            weights.isNotEmpty
                                ? '${weights.first.weight} კგ'
                                : '-',
                            Icons.balance,
                            Colors.green,
                          ),
                          _buildStatItem(
                            'პირველი ჩანაწერი',
                            weights.isNotEmpty
                                ? _formatDateShort(weights.last.date)
                                : '-',
                            Icons.calendar_today,
                            Colors.orange,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  
                  Expanded(
                    child: weights.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.balance,
                                  size: 80,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'ჯერ არ არის ჩანაწერები',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'დაამატეთ პირველი ჩანაწერი',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: weights.length,
                            separatorBuilder: (context, index) =>
                                const Divider(height: 0),
                            itemBuilder: (context, index) {
                              final weight = weights[index];
                              return Dismissible(
                                key: Key(weight.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  color: Colors.red,
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(Icons.delete,
                                      color: Colors.white),
                                ),
                                confirmDismiss: (direction) async {
                                  return await showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('ჩანაწერის წაშლა'),
                                      content: const Text(
                                          'დარწმუნებული ხართ, რომ გსურთ ამ ჩანაწერის წაშლა?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(false),
                                          child: const Text('გაუქმება'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(true),
                                          child: const Text('წაშლა',
                                              style: TextStyle(
                                                  color: Colors.red)),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                onDismissed: (direction) =>
                                    _deleteWeight(weight.id),
                                child: ListTile(
                                  leading: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.balance,
                                      color: Colors.blue.shade800,
                                    ),
                                  ),
                                  title: Text(
                                    '${weight.weight} კგ',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(_formatDate(weight.date)),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        color: Colors.red),
                                    onPressed: () => _deleteWeight(weight.id),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addWeight,
        icon: const Icon(Icons.add),
        label: const Text('წონის დამატება'),
        backgroundColor: Colors.blue.shade800,
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return '$day.$month.$year';
  }

  String _formatDateShort(DateTime date) {
    return '${date.day}.${date.month}';
  }
}