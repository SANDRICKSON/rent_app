import 'package:flutter/material.dart';
import 'package:life_message_ai/l10n/l10n.dart';
import 'package:life_message_ai/screens/pages/secret_agent.dart';


class PremiumHeader extends StatelessWidget {
  final int count;

  const PremiumHeader({
    super.key,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final isLargeScreen = screenWidth > 700;

    return Container(
      padding: EdgeInsets.all(
        isLargeScreen
            ? 32
            : isSmallScreen
                ? 20
                : 28,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4F46E5), Color(0xFF4338CA)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isLargeScreen ? 32 : 28),
          topRight: Radius.circular(isLargeScreen ? 32 : 28),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTitle(context, isSmallScreen, isLargeScreen),
          const SizedBox(height: 8),
          _buildSubtitle(context, isSmallScreen, isLargeScreen),
          const SizedBox(height: 8),
          
          // ორიგინალური PRO ღილაკი და ახალი Secret Agent ღილაკი
          isLargeScreen
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildProButton(context),
                    const SizedBox(width: 12),
                    _buildSecretAgentButton(context),
                  ],
                )
              : Column(
                  children: [
                    _buildProButton(context),
                    const SizedBox(height: 8),
                    _buildSecretAgentButton(context),
                  ],
                ),
          
          if (count < 5) const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTitle(
    BuildContext context,
    bool isSmall,
    bool isLarge,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.auto_awesome_rounded,
          color: Colors.white,
          size: isLarge ? 36 : isSmall ? 24 : 30,
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            context.l10n.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isLarge ? 28 : isSmall ? 20 : 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.8,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubtitle(
    BuildContext context,
    bool isSmall,
    bool isLarge,
  ) {
    return Text(
      context.l10n.subtitle,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: isLarge ? 16 : isSmall ? 12 : 14,
        color: const Color(0xFFC7D2FE),
        height: 1.5,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildProButton(BuildContext context) {
    return TextButton(
      onPressed: () {
        // TODO: navigate to premium
      },
      style: TextButton.styleFrom(
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.diamond, color: Colors.blueAccent, size: 16),
          SizedBox(width: 4),
          Text(
            'PRO',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  
  Widget _buildSecretAgentButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const SecretAgent(), 
          ),
        );
      },
      icon: const Icon(Icons.security, size: 18),
      label: Text(context.l10n.secretAgent),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF15803D), 
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.2),
      ),
    );
  }
}