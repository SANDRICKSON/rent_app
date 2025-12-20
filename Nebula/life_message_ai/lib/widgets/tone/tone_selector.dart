// lib/widgets/tone_selector.dart
import 'package:flutter/material.dart';

class ToneSelector extends StatelessWidget {
  final String selectedTone;
  final Function(String) onToneSelected;
  final Function(String) getToneText;
  final Map<String, String> tones;
  final Animation<double>? animation;

  const ToneSelector({
    Key? key,
    required this.selectedTone,
    required this.onToneSelected,
    required this.getToneText,
    required this.tones,
    this.animation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final isLargeScreen = screenWidth > 600;
    final crossAxisCount = isSmallScreen ? 2 : (isLargeScreen ? 4 : 2);

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: isSmallScreen ? 12 : 16,
      crossAxisSpacing: isSmallScreen ? 12 : 16,
      childAspectRatio: isSmallScreen ? 2.8 : (isLargeScreen ? 3.2 : 3.0),
      children: tones.entries.map((entry) {
        Widget toneButton = GestureDetector(
          onTap: () => onToneSelected(entry.key),
          child: Container(
            decoration: BoxDecoration(
              gradient: selectedTone == entry.key
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF4F46E5), Color(0xFF6366F1)],
                    )
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.white, Color(0xFFF9FAFB)],
                    ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selectedTone == entry.key
                    ? const Color(0xFF4F46E5)
                    : const Color(0xFFE5E7EB),
                width: 2,
              ),
              boxShadow: selectedTone == entry.key
                  ? [
                      BoxShadow(
                        color: const Color(0xFF4F46E5).withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  getToneText(entry.key),
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w600,
                    color: selectedTone == entry.key
                        ? Colors.white
                        : const Color(0xFF1F2937),
                    letterSpacing: -0.2,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ),
          ),
        );

        if (animation != null) {
          return ScaleTransition(scale: animation!, child: toneButton);
        }

        return toneButton;
      }).toList(),
    );
  }
}