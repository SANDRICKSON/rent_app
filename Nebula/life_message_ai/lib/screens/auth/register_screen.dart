import 'package:flutter/material.dart';
import 'package:life_message_ai/main.dart';
import 'package:life_message_ai/l10n/l10n.dart';
import 'package:life_message_ai/services/auth_services.dart';

import 'package:life_message_ai/services/shared_prefs_service.dart';
import 'package:life_message_ai/widgets/auth/auth_text_field.dart';
import 'package:life_message_ai/widgets/auth/auth_button.dart';
import 'package:life_message_ai/widgets/auth/error_text.dart';
import 'package:life_message_ai/widgets/auth/auth_footer.dart';
import 'package:life_message_ai/widgets/auth/language_switcher.dart';
import 'package:life_message_ai/utils/constants.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String _error = '';

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = '';
    });

    final result = await AuthService.register(
      username: _usernameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (result['success'] == true) {
      await _handleAutoLogin();
    } else {
      setState(() {
        _error = result['error'] ?? context.l10n.serverError;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleAutoLogin() async {
    final result = await AuthService.autoLogin(
      username: _usernameController.text,
      password: _passwordController.text,
    );

    if (result['success'] == true) {
      await SharedPrefsService.saveToken(result['token']!);
      await SharedPrefsService.saveUsername(_usernameController.text);
      _showSuccessAndRedirect();
    } else {
      _showSuccessDialog(loginSuccess: false);
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessAndRedirect() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _buildSuccessDialog(
        title: context.l10n.registrationSuccess,
        message: '${context.l10n.welcomeBack}, ${_usernameController.text}!\n${context.l10n.autoLoginSuccess}',
        buttonText: 'Continue',
        onPressed: () {
          Navigator.pop(context);
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/home',
            (route) => false,
          );
        },
      ),
    );
  }

  void _showSuccessDialog({required bool loginSuccess}) {
    showDialog(
      context: context,
      builder: (_) => _buildSuccessDialog(
        title: context.l10n.registrationSuccess,
        message: loginSuccess
            ? context.l10n.registrationCompleted
            : '${context.l10n.pleaseLogin}\n(${context.l10n.autoLoginFailed})',
        buttonText: loginSuccess ? 'Continue' : 'Login',
        onPressed: () {
          Navigator.pop(context);
          if (loginSuccess) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
              (route) => false,
            );
          } else {
            Navigator.pushReplacementNamed(context, '/login');
          }
        },
      ),
    );
  }

  AlertDialog _buildSuccessDialog({
    required String title,
    required String message,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 50),
          const SizedBox(height: AppSpacing.md),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onPressed,
          child: Text(
            buttonText,
            style: const TextStyle(color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  void _handleLanguageToggle() async {
    final lang = await SharedPrefsService.getCurrentLanguage();
    MyApp.setLocale(context, Locale(lang));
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
                  /// HEADER
                  Stack(
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Text(
                              context.l10n.createAccount,
                              style: TextStyle(
                                fontSize: isSmallScreen ? 20 : 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.joinToday,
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
                        child: LanguageSwitcher(
                          onLanguageChanged: _handleLanguageToggle,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: isSmallScreen ? AppSpacing.lg : AppSpacing.xl),

                  /// USERNAME
                  AuthTextField(
                    controller: _usernameController,
                    hintText: context.l10n.username,
                    validator: (v) =>
                        v!.isEmpty ? context.l10n.requiredField : null,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  /// EMAIL
                  AuthTextField(
                    controller: _emailController,
                    hintText: 'you@example.com',
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) =>
                        v!.contains('@') ? null : context.l10n.invalidEmail,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  /// PASSWORD
                  AuthTextField(
                    controller: _passwordController,
                    hintText: context.l10n.password,
                    obscureText: true,
                    showVisibilityToggle: true,
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return context.l10n.requiredField;
                      }
                      if (v.length < 6) {
                        return context.l10n.passwordTooShort;
                      }
                      return null;
                    },
                  ),

                  ErrorText(error: _error),

                  SizedBox(height: isSmallScreen ? AppSpacing.lg : AppSpacing.xl),

                 
                  AuthButton(
                    onPressed: _handleRegister,
                    isLoading: _isLoading,
                    text: context.l10n.signUp,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  /// LOGIN FOOTER
                  AuthFooter(
                    text: context.l10n.alreadyHaveAccount,
                    buttonText: context.l10n.login,
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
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
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}