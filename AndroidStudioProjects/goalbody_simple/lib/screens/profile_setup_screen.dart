import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../providers/app_providers.dart';
import '../models/user.dart';
import '../services/shared_prefs_service.dart';
import 'dashboard_screen.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedGender;
  final _ageController = TextEditingController();
  final _currentWeightController = TextEditingController();
  final _targetWeightController = TextEditingController();
  bool _isLoading = false;

  final List<String> _genders = ['მამრობითი', 'მდედრობითი', 'სხვა'];

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final user = ref.read(authProvider);
    if (user == null) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('მომხმარებელი არ მოიძებნა')),
      );
      return;
    }

    try {
     
      final sharedPrefs = SharedPrefsService();
      await sharedPrefs.saveUserProfileInfo(
        gender: _selectedGender!,
        age: int.parse(_ageController.text),
        currentWeight: double.parse(_currentWeightController.text),
        targetWeight: double.parse(_targetWeightController.text),
      );

      
      final usersBox = Hive.box<User>('users');
      final userIndex = usersBox.values.toList().indexWhere((u) => u.id == user.id);
      
      if (userIndex != -1) {
        final existingUser = usersBox.getAt(userIndex);
        if (existingUser != null) {
          final updatedUser = User(
            id: existingUser.id,
            email: existingUser.email,
            name: existingUser.name,
            password: existingUser.password,
            gender: _selectedGender,
            age: int.parse(_ageController.text),
            currentWeight: double.parse(_currentWeightController.text),
            targetWeight: double.parse(_targetWeightController.text),
            createdAt: existingUser.createdAt,
          );
          await usersBox.putAt(userIndex, updatedUser);
        }
      }

   
      ref.invalidate(userProfileProvider);
      ref.invalidate(currentWeightProvider);
      ref.invalidate(targetWeightProvider);

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('პროფილი წარმატებით შეინახა')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const DashboardScreen(),
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('შეცდომა: $e')),
      );
    }
  }

  @override
  void dispose() {
    _ageController.dispose();
    _currentWeightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('პროფილის შევსება'),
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
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Text(
                  'გთხოვთ შეავსოთ თქვენი ინფორმაცია',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'ეს ინფორმაცია გვეხმარება თქვენი პროგრესის უკეთესად თვალყურის დევნებაში',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: const InputDecoration(
                    labelText: 'სქესი',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  items: _genders
                      .map((gender) => DropdownMenuItem(
                            value: gender,
                            child: Text(gender),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'გთხოვთ აირჩიეთ სქესი';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _ageController,
                  decoration: const InputDecoration(
                    labelText: 'ასაკი',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'გთხოვთ შეიყვანეთ ასაკი';
                    }
                    final age = int.tryParse(value);
                    if (age == null || age < 1 || age > 150) {
                      return 'გთხოვთ შეიყვანეთ სწორი ასაკი (1-150)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _currentWeightController,
                  decoration: const InputDecoration(
                    labelText: 'მიმდინარე წონა (კგ)',
                    prefixIcon: Icon(Icons.line_weight),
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
                const SizedBox(height: 16),
                TextFormField(
                  controller: _targetWeightController,
                  decoration: const InputDecoration(
                    labelText: 'სამიზნე წონა (კგ)',
                    prefixIcon: Icon(Icons.flag),
                    border: OutlineInputBorder(),
                    hintText: 'მაგ: 70.0',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'გთხოვთ შეიყვანეთ სამიზნე წონა';
                    }
                    final weight = double.tryParse(value);
                    if (weight == null || weight < 1 || weight > 500) {
                      return 'გთხოვთ შეიყვანეთ სწორი წონა (1-500)';
                    }
                    if (_currentWeightController.text.isNotEmpty) {
                      final currentWeight = double.tryParse(_currentWeightController.text);
                      if (currentWeight != null && weight >= currentWeight) {
                        return 'სამიზნე წონა უნდა იყოს მიმდინარე წონაზე ნაკლები';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 40),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'შენახვა',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DashboardScreen(),
                    ),
                  ),
                  child: const Text('გამოტოვება'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}