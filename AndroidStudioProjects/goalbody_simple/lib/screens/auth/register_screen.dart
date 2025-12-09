import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalbody_simple/screens/auth/login_screen.dart';
import 'package:goalbody_simple/screens/profile_setup_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../providers/app_providers.dart';
import '../../models/user.dart';
import '../../services/shared_prefs_service.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String _generateUserId() {
    return 'user_${DateTime.now().millisecondsSinceEpoch}_${_emailController.text.hashCode}';
  }

  void _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final usersBox = Hive.box<User>('users');

      final email = _emailController.text.trim().toLowerCase();

      final existingUser = usersBox.values.firstWhere(
        (user) => user.email.trim().toLowerCase() == email,
        orElse: () => User(id: '', email: '', name: '', password: ''),
      );

     if (existingUser.email.isNotEmpty) {
  setState(() => _isLoading = false);
  
  ScaffoldMessenger.of(context).clearSnackBars();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.white,
            size: 22,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'ეს ელ-ფოსტა უკვე რეგისტრირებულია',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.red.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: EdgeInsets.all(16),
      duration: Duration(seconds: 3),
      action: SnackBarAction(
        label: 'შესვლა',
        textColor: Colors.white,
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        },
      ),
    ),
  );
  
  return;
} 

      final userId = _generateUserId();
      final user = User(
        id: userId,
        email: _emailController.text,
        name: _nameController.text,
        password: _passwordController.text,
      );

      await usersBox.add(user);

      final sharedPrefs = SharedPrefsService();
      await sharedPrefs.saveUserBasicInfo(
        id: userId,
        email: _emailController.text,
        name: _nameController.text,
      );

      ref.read(authProvider.notifier).state = user;

      setState(() => _isLoading = false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ProfileSetupScreen()),
      );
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

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleConfirmPasswordVisibility() {
    setState(() {
      _obscureConfirmPassword = !_obscureConfirmPassword;
    });
  }

  void _navigateToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final iconSize = isSmallScreen ? 24.0 : 28.0;
    final paddingValue = isSmallScreen ? 16.0 : 24.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('რეგისტრაცია'),
        centerTitle: true,
        elevation: 0,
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
          padding: EdgeInsets.all(paddingValue),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.fitness_center,
                        size: isSmallScreen ? 60.0 : 80.0,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'GoalBody',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 24 : 32,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'შექმენით ახალი ანგარიში',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'სახელი',
                    prefixIcon: Icon(
                      Icons.person_outline,
                      size: iconSize,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'გთხოვთ შეიყვანეთ სახელი';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'ელ-ფოსტა',
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      size: iconSize,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'გთხოვთ შეიყვანეთ ელ-ფოსტა';
                    }
                    if (!value.contains('@')) {
                      return 'გთხოვთ შეიყვანეთ სწორი ელ-ფოსტა';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: 'პაროლი',
                    prefixIcon: Icon(
                      Icons.lock_outline,
                      size: iconSize,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: iconSize,
                        color: Colors.grey.shade600,
                      ),
                      onPressed: _togglePasswordVisibility,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  obscureText: _obscurePassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'გთხოვთ შეიყვანეთ პაროლი';
                    }
                    if (value.length < 6) {
                      return 'პაროლი უნდა შეიცავდეს მინიმუმ 6 სიმბოლოს';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmPasswordController,
                  decoration: InputDecoration(
                    labelText: 'დაადასტურეთ პაროლი',
                    prefixIcon: Icon(
                      Icons.lock_reset_outlined,
                      size: iconSize,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: iconSize,
                        color: Colors.grey.shade600,
                      ),
                      onPressed: _toggleConfirmPasswordVisibility,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  obscureText: _obscureConfirmPassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'გთხოვთ დაადასტურეთ პაროლი';
                    }
                    if (value != _passwordController.text) {
                      return 'პაროლები არ ემთხვევა';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.security_outlined,
                            size: 16,
                            color: Colors.blue.shade800,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'პაროლის მოთხოვნები:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildRequirementRow(
                        'მინიმუმ 6 სიმბოლო',
                        Icons.check_circle_outline,
                        iconSize: 14,
                      ),
                      _buildRequirementRow(
                        'ორივე ველში ერთნაირი პაროლი',
                        Icons.sync_outlined,
                        iconSize: 14,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  ElevatedButton.icon(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: isSmallScreen ? 14 : 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(
                      Icons.app_registration_outlined,
                      size: iconSize,
                    ),
                    label: Text(
                      'რეგისტრაცია',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 16 : 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade50,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.account_circle_outlined,
                        size: 18,
                        color: Colors.grey.shade700,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'უკვე გაქვთ ანგარიში?',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14,
                        ),
                      ),
                      TextButton(
                        onPressed: _navigateToLogin,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'შესვლა',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_outlined,
                              size: 16,
                              color: Theme.of(context).primaryColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isSmallScreen) ...[
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildFitnessIcon(Icons.run_circle_outlined, 'აქტიურობა'),
                      _buildFitnessIcon(Icons.monitor_weight_outlined, 'ტრეკინგი'),
                      _buildFitnessIcon(Icons.insights_outlined, 'ანალიტიკა'),
                      _buildFitnessIcon(Icons.people_outline, 'გუნდი'),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequirementRow(String text, IconData icon, {double iconSize = 16}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: iconSize,
            color: Colors.blue.shade700,
          ),
          const SizedBox(width: 8),
          Text(
            '• $text',
            style: TextStyle(
              color: Colors.blue.shade700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFitnessIcon(IconData icon, String label) {
    return Column(
      children: [
        Icon(
          icon,
          size: 32,
          color: Theme.of(context).primaryColor.withOpacity(0.7),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}