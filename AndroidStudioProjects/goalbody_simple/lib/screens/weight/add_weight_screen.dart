import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../providers/app_providers.dart';
import '../../models/weight.dart';
import '../../services/shared_prefs_service.dart';

class AddWeightScreen extends ConsumerStatefulWidget {
  const AddWeightScreen({super.key});

  @override
  ConsumerState<AddWeightScreen> createState() => _AddWeightScreenState();
}

class _AddWeightScreenState extends ConsumerState<AddWeightScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  DateTime? _selectedDate;
  bool _isLoading = false;

  Future<void> _selectDate() async {
    final initialDate = _selectedDate ?? DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _saveWeight() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authProvider);
      if (user == null) throw Exception('User not logged in');

      final weightValue = double.parse(_weightController.text);

      final weight = Weight(
        id: 'weight_${DateTime.now().millisecondsSinceEpoch}',
        userId: user.id,
        weight: weightValue,
        date: _selectedDate!,
      );

      final weightsBox = Hive.box<Weight>('weights');
      await weightsBox.add(weight);

      final sharedPrefs = SharedPrefsService();
      await sharedPrefs.updateCurrentWeight(weightValue);

      setState(() => _isLoading = false);

      ref.invalidate(weightsProvider);
      ref.invalidate(currentWeightProvider);

      final userInfo = await sharedPrefs.getCompleteUserInfo();
      final targetWeight = userInfo?['targetWeight'] as double?;

      if (targetWeight != null && weightValue <= targetWeight) {

        if (mounted) {
          _showTargetReachedDialog(sharedPrefs, targetWeight);
        }
      } else {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('შეცდომა: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showTargetReachedDialog(SharedPrefsService sharedPrefs, double currentTarget) async {
    final newTargetController = TextEditingController();

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.celebration, color: Colors.amber, size: 28),
            SizedBox(width: 8),
            Text('გილოცავთ! 🎉'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'თქვენ მიაღწიეთ თქვენს სამიზნე წონას!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${currentTarget.toStringAsFixed(1)} კგ',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'დააყენეთ ახალი სამიზნე წონა',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newTargetController,
                decoration: InputDecoration(
                  labelText: 'ახალი სამიზნე წონა (კგ)',
                  hintText: 'მაგ: 70.0',
                  prefixIcon: const Icon(Icons.scale),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, true);
            },
            child: const Text('გამოტოვება'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (newTargetController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('გთხოვთ შეიყვანეთ ახალი სამიზნე წონა')),
                );
                return;
              }

              try {
                final newTarget = double.parse(newTargetController.text);
                if (newTarget <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('სამიზნე წონა უნდა იყოს დადებითი რიცხვი')),
                  );
                  return;
                }

                await sharedPrefs.updateTargetWeight(newTarget);
                ref.invalidate(userProfileProvider);

                if (mounted) {
                  Navigator.pop(context);
                  Navigator.pop(context, true);
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('შეცდომა: $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade800,
            ),
            child: const Text('შენახვა'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('წონის დამატება'),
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
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Text(
                'შეიყვანეთ თქვენი წონა',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(
                  labelText: 'წონა (კგ)',
                  prefixIcon: Icon(Icons.scale),
                  border: OutlineInputBorder(),
                  hintText: 'მაგ: 75.5',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'გთხოვთ შეიყვანეთ წონა';
                  }
                  final weight = double.tryParse(value);
                  if (weight == null || weight < 1 || weight > 500) {
                    return 'გთხოვთ შეიყვანეთ სწორი წონა (1-500)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              GestureDetector(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).inputDecorationTheme.fillColor ?? Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white12
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.blue.shade300
                            : Colors.blue.shade800,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'თარიღი',
                              style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white60
                                    : Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              _selectedDate == null
                                  ? 'თარიղი არ არის შერჩეული'
                                  : _formatDate(_selectedDate!),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white54
                            : Colors.grey.shade600,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.blue.shade900.withOpacity(0.3)
                      : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.blue.shade700.withOpacity(0.5)
                        : Colors.blue.shade100,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.blue.shade300
                          : Colors.blue.shade800,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'რეგულარული წონის ჩაწერა დაგეხმარებათ პროგრესის უკეთესად თვალყურის დევნებაში',
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.blue.shade800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _isLoading ? null : _saveWeight,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: Colors.blue.shade800,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text(
                        'შენახვა',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
              const SizedBox(height: 16),

              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('გაუქმება'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return '$day.$month.$year';
  }
}