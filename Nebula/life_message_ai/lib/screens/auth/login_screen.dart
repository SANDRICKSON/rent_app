import 'package:flutter/material.dart';
import 'package:life_message_ai/screens/pages/home_screen.dart';
import 'package:life_message_ai/main.dart';
import 'package:life_message_ai/l10n/l10n.dart';
import 'package:life_message_ai/services/auth_services.dart';
import 'package:life_message_ai/services/shared_prefs_service.dart';
import 'package:life_message_ai/widgets/auth/auth_footer.dart';
import 'package:life_message_ai/widgets/auth/auth_text_field.dart';
import 'package:life_message_ai/widgets/auth/auth_button.dart';
import 'package:life_message_ai/widgets/auth/error_text.dart';
import 'package:life_message_ai/widgets/auth/language_switcher.dart';
import 'package:life_message_ai/utils/constants.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkExistingToken();
    });
  }

  Future<void> _checkExistingToken() async {
    try {
      final isLoggedIn = await SharedPrefsService.isLoggedIn();
      if (isLoggedIn && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
        );
      }
    } catch (e) {
      print('Token check error: $e');
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    if (!mounted) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final result = await AuthService.login(
        username: _usernameController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        await SharedPrefsService.saveToken(result['token']!);
        await SharedPrefsService.saveUsername(_usernameController.text);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
        );
      } else {
        setState(() {
          _error = result['error'] ?? context.l10n.invalidCredentials;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      
      setState(() {
        _error = context.l10n.loginError;
        _isLoading = false;
      });
    }
  }

  void _handleLanguageToggle() async {
    final lang = await SharedPrefsService.getCurrentLanguage();
    if (mounted) {
      MyApp.setLocale(context, Locale(lang));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < AppBreakpoints.medium;
    final containerWidth = isSmallScreen ? screenWidth * 0.9 : 400.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xl,
          ),
          child: Container(
            width: containerWidth,
            padding: EdgeInsets.all(isSmallScreen ? AppSpacing.lg : AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// HEADER - რეგისტრაციის გვერდის მსგავსი სტრუქტურა
                  Stack(
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Text(
                              context.l10n.welcomeBack,
                              style: TextStyle(
                                fontSize: isSmallScreen ? 20 : 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.loginToContinue,
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: isSmallScreen ? 14 : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 300),
                          opacity: _isLoading ? 0.5 : 1.0,
                          child: IgnorePointer(
                            ignoring: _isLoading,
                            child: LanguageSwitcher(
                              onLanguageChanged: _handleLanguageToggle,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: isSmallScreen ? AppSpacing.lg : AppSpacing.xl),

                  /// USERNAME FIELD
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: _isLoading ? 0.7 : 1.0,
                    child: IgnorePointer(
                      ignoring: _isLoading,
                      child: AuthTextField(
                        prefixIcon: Icons.person_outline,
                        controller: _usernameController,
                        hintText: context.l10n.username,
                        validator: (v) =>
                            v!.isEmpty ? context.l10n.requiredField : null,
                        textInputAction: TextInputAction.next,
                        enabled: !_isLoading,
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  /// PASSWORD FIELD
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: _isLoading ? 0.7 : 1.0,
                    child: IgnorePointer(
                      ignoring: _isLoading,
                      child: AuthTextField(
                        controller: _passwordController,
                        hintText: context.l10n.password,
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                        showVisibilityToggle: true,
                        validator: (v) =>
                            v!.isEmpty ? context.l10n.requiredField : null,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _isLoading ? null : _handleLogin(),
                        enabled: !_isLoading,
                      ),
                    ),
                  ),

                  /// ERROR MESSAGE
                  if (_error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: _error.isNotEmpty ? 1.0 : 0.0,
                        child: ErrorText(error: _error),
                      ),
                    ),

                  SizedBox(height: isSmallScreen ? AppSpacing.lg : AppSpacing.xl),

                  /// LOGIN BUTTON
                  AuthButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    isLoading: _isLoading,
                    text: context.l10n.login,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  /// SIGN UP FOOTER
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: _isLoading ? 0.5 : 1.0,
                    child: IgnorePointer(
                      ignoring: _isLoading,
                      child: AuthFooter(
                        text: context.l10n.noAccount,
                        buttonText: context.l10n.signUp,
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/register');
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}