import 'package:flutter/material.dart';
import 'package:country_icons/country_icons.dart';
import 'package:life_message_ai/services/shared_prefs_service.dart';

class LanguageSwitcher extends StatelessWidget {
  final VoidCallback onLanguageChanged;

  const LanguageSwitcher({
    Key? key,
    required this.onLanguageChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: SharedPrefsService.getCurrentLanguageFlag(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          );
        }

        final flagCode = snapshot.data ?? 'us';
        return IconButton(
          onPressed: () async {
            await SharedPrefsService.toggleLanguage();
            onLanguageChanged();
          },
          icon: SizedBox(
            width: 24,
            height: 24,
            child: _buildFlagIcon(flagCode),
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        );
      },
    );
  }

  Widget _buildFlagIcon(String flagCode) {
    try {
      if (flagCode == 'ge') {
        return Image.asset(
          'assets/png/flags/georgia.png',
          width: 24,
          height: 24,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            print('Error loading PNG flag: $error');
            return CountryIcons.getSvgFlag('ge');
          },
        );
      } else {
        return CountryIcons.getSvgFlag('us');
      }
    } catch (e) {
      print('Error in _buildFlagIcon: $e');
      return const Icon(
        Icons.language,
        size: 24,
        color: Colors.white,
      );
    }
  }
}