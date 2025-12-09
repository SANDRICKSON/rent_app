import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalbody_simple/screens/auth/register_screen.dart';
import 'package:goalbody_simple/screens/profile_setup_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../providers/app_providers.dart';
import '../../models/user.dart';
import '../../services/shared_prefs_service.dart';
import '../dashboard_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  String _generateUserId(String email) {
    return 'user_${DateTime.now().millisecondsSinceEpoch}_${email.hashCode}';
  }

  Future<void> _login() async {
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
        
        if (existingUser.password != _passwordController.text) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('პაროლი არასწორია'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        
       
        final sharedPrefs = SharedPrefsService();
        await sharedPrefs.saveUserBasicInfo(
          id: existingUser.id,
          email: existingUser.email,
          name: existingUser.name,
        );

        ref.read(authProvider.notifier).state = existingUser;
        ref.invalidate(userProfileProvider);

        setState(() => _isLoading = false);

        final profileInfo = await sharedPrefs.getUserProfileInfo();

        if (profileInfo != null && profileInfo.isNotEmpty) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ProfileSetupScreen()),
          );
        }
      } 
      
      else {
        final newUser = User(
          id: _generateUserId(email),
          email: _emailController.text.trim(),
          name: _emailController.text.split('@').first,
          password: _passwordController.text,
        );

        
        await usersBox.add(newUser);

        final sharedPrefs = SharedPrefsService();
        await sharedPrefs.saveUserBasicInfo(
          id: newUser.id,
          email: newUser.email,
          name: newUser.name,
        );

        ref.read(authProvider.notifier).state = newUser;
        ref.invalidate(userProfileProvider);

        setState(() => _isLoading = false);

        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfileSetupScreen()),
        );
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

  void _navigateToRegister() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );
  }

  void _togglePasswordVisibility() {
    setState(() => _obscurePassword = !_obscurePassword);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final iconSize = isSmallScreen ? 24.0 : 28.0;
    final paddingValue = isSmallScreen ? 16.0 : 24.0;
    final logoSize = isSmallScreen ? 70.0 : 90.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'GoalBody Visualiser',
          style: TextStyle(fontSize: isSmallScreen ? 18 : 22),
        ),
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
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(paddingValue),
          child: Column(
            children: [
              SizedBox(height: isSmallScreen ? 10 : 20),
              Container(
                margin: EdgeInsets.only(bottom: 10),
                child: Column(
                  children: [
                    Icon(
                      Icons.fitness_center,
                      size: logoSize,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(height: 8),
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
              SizedBox(height: 20),
              Text(
                'კეთილი იყოს თქვენი მობრძანება!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: isSmallScreen ? 22 : 28,
                    ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 6),
              Text(
                'შეიყვანეთ თქვენი ინფორმაცია შესასვლელად',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: isSmallScreen ? 14 : 16,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isSmallScreen ? 30 : 40),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'ელ-ფოსტა',
                        prefixIcon: Icon(
                          Icons.email_outlined,
                          size: iconSize,
                        ),
                        suffixIcon: Icon(
                          Icons.mail_outline,
                          size: iconSize,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'შეიყვანეთ ელ-ფოსტა';
                        if (!v.contains('@')) return 'ელ-ფოსტა არასწორია';
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'პაროლი',
                        prefixIcon: Icon(
                          Icons.lock_outline,
                          size: iconSize,
                        ),
                        suffixIcon: IconButton(
                          onPressed: _togglePasswordVisibility,
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: iconSize,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'შეიყვანეთ პაროლი';
                        if (v.length < 6) return 'მინიმუმ 6 სიმბოლო';
                        return null;
                      },
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade100),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: Colors.blue.shade800,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'მინიმუმ 6 სიმბოლო',
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: isSmallScreen ? 24 : 32),
                    _isLoading
                        ? const CircularProgressIndicator()
                        : ElevatedButton.icon(
                            icon: Icon(
                              Icons.login_outlined,
                              size: iconSize,
                            ),
                            label: Text(
                              'შესვლა',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 16 : 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: isSmallScreen ? 14 : 18,
                                horizontal: isSmallScreen ? 24 : 32,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _login,
                          ),
                    SizedBox(height: 14),
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey.shade50,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_add_outlined,
                            size: 18,
                            color: Colors.grey.shade700,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'არ გაქვთ ანგარიში?',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: isSmallScreen ? 14 : 16,
                            ),
                          ),
                          TextButton(
                            onPressed: _navigateToRegister,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  'რეგისტრაცია',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                    fontSize: isSmallScreen ? 14 : 16,
                                  ),
                                ),
                                SizedBox(width: 4),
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
                      SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildFeatureIcon(Icons.trending_up_outlined, 'პროგრესი'),
                          _buildFeatureIcon(Icons.bar_chart_outlined, 'ანალიტიკა'),
                          _buildFeatureIcon(Icons.group_outlined, 'სოციალური'),
                          _buildFeatureIcon(Icons.notifications_active_outlined, 'შეტყობინებები'),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureIcon(IconData icon, String label) {
    return Column(
      children: [
        Icon(
          icon,
          size: 32,
          color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
        ),
        SizedBox(height: 4),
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