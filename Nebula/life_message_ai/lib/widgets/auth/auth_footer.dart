import 'package:flutter/material.dart';

class AuthFooter extends StatelessWidget {
  final String text;
  final String buttonText;
  final VoidCallback onPressed;

  const AuthFooter({
    Key? key,
    required this.text,
    required this.buttonText,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(fontSize: 14, color: Colors.grey),
        children: [
          WidgetSpan(
            child: GestureDetector(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  buttonText,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF818CF8),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}