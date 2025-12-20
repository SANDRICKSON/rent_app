import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:life_message_ai/api/api_list.dart';
import 'package:life_message_ai/models/reply_card.dart';
import 'package:life_message_ai/screens/auth/login_screen.dart';
import 'package:life_message_ai/services/api_services.dart';
import 'package:life_message_ai/widgets/home/premium_header.dart';
import 'package:life_message_ai/widgets/image/image_uploader.dart';
import 'package:life_message_ai/widgets/tone/tone_selector.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:life_message_ai/l10n/l10n.dart';
import 'package:life_message_ai/main.dart';
import 'package:life_message_ai/services/image_picker_service.dart';


class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  File? _selectedImage;
  String _description = '';
  List<ReplyCard> _replies = [];
  bool _loading = false;
  String _tone = 'friendly';
  int _count = 0;
  String _outputLang = 'Georgian';
  Map<String, String> _feedbackInputs = {};
  final ImagePickerService _imagePickerService = ImagePickerService();
  ApiService? _apiService;

  // Animation controllers
  late AnimationController _pulseController;
  late AnimationController _slideController;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _slideAnimation;

  // Tones mapping
  final Map<String, String> _tones = {
    'friendly': 'tones_friendly',
    'formal': 'tones_formal',
    'funny': 'tones_funny',
    'romantic': 'tones_romantic',
  };

  // Scroll controller for main content
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadPreferences();

    // Initialize animations
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _slideController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // --- Helper Methods ---
  String _getToneText(String toneKey) {
    switch (toneKey) {
      case 'friendly':
        return context.l10n.tones_friendly;
      case 'formal':
        return context.l10n.tones_formal;
      case 'funny':
        return context.l10n.tones_funny;
      case 'romantic':
        return context.l10n.tones_romantic;
      default:
        return toneKey;
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _tone = prefs.getString('user_tone') ?? 'friendly';
      _count = prefs.getInt('user_count') ?? 0;
      _outputLang = prefs.getString('output_lang') ?? 'Georgian';
    });
  }

  Future<void> _savePreference(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) {
      await prefs.setString(key, value);
    } else if (value is int) {
      await prefs.setInt(key, value);
    }
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // --- Image Uploader Handlers ---
  void _handleImageSelected(File? image) {
    setState(() => _selectedImage = image);
  }

  void _handleImageCleared() {
    setState(() => _selectedImage = null);
  }

  // --- Tone Selector Handlers ---
  void _handleToneSelected(String tone) {
    setState(() => _tone = tone);
    _savePreference('user_tone', tone);
  }

  // --- Logout Method ---
  Future<void> _logout() async {
    // აჩვენებს დადასტურების დიალოგს
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.logoutTitle),
        content: Text(context.l10n.logoutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(context.l10n.logout),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      // მოშორება token-ის
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await prefs.remove('user_tone');
      await prefs.remove('user_count');
      await prefs.remove('output_lang');

      // გადამისამართება login გვერდზე
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (context) => LoginPage()));
    }
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade300, size: 20),
            const SizedBox(width: 10),
            Text(message, style: const TextStyle(color: Colors.white)),
          ],
        ),
        backgroundColor: const Color(0xFF1F2937),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF7F1D1D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  // --- API Calls ---
  Future<void> _handleSubmit() async {
    if (_loading || _description.isEmpty) return;

    setState(() => _loading = true);

    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        _showErrorSnackbar(context.l10n.pleaseLogin);
        return;
      }

      _apiService ??= ApiService(token);
      
      final result = await _apiService!.generateMessage(
        description: _description,
        tone: _tone,
        outputLanguage: _outputLang,
        image: _selectedImage,
      );

      if (result['success'] == true) {
        final List<dynamic> repliesData = result['data']['replies'] ?? [];
        final newCards = repliesData
            .map(
              (text) => ReplyCard(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                text: text.toString(),
              ),
            )
            .toList();

        setState(() {
          _replies = [...newCards, ..._replies];
          _count++;
        });

        await _savePreference('user_count', _count);
        _showSuccessSnackbar(context.l10n.generationSuccess);

        // Scroll to show new replies
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
          );
        });
      } else {
        _showErrorSnackbar(
          '${context.l10n.serverError}: ${result['error'] ?? 'Unknown error'}',
        );
      }
    } catch (error) {
      _showErrorSnackbar(context.l10n.serverError);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _handleRefine(String cardId) async {
    final card = _replies.firstWhere((r) => r.id == cardId);
    final feedback = _feedbackInputs[cardId];
    if (feedback == null || feedback.isEmpty) return;

    setState(() => _loading = true);

    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiList.refineMessage),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'original_text': card.text,
          'feedback': feedback,
          'language': _outputLang,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> repliesData = data['replies'] ?? [];
        final newCards = repliesData
            .map(
              (text) => ReplyCard(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                text: text.toString(),
              ),
            )
            .toList();

        final index = _replies.indexWhere((r) => r.id == cardId);
        final newList = List<ReplyCard>.from(_replies);
        newList.insertAll(index + 1, newCards);

        setState(() {
          _replies = newList;
          _toggleRefine(cardId);
          _feedbackInputs.remove(cardId);
        });

        _showSuccessSnackbar(context.l10n.refineSuccess);
      }
    } catch (e) {
      _showErrorSnackbar(context.l10n.serverError);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _handleGenerateImage(String cardId) async {
    final card = _replies.firstWhere((r) => r.id == cardId);

    setState(() {
      _replies = _replies.map((r) {
        if (r.id == cardId) {
          return r.copyWith(isLoadingImage: true);
        }
        return r;
      }).toList();
    });

    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiList.generateMeme),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'text': card.text}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final imageUrl = data['image_url'];

        setState(() {
          _replies = _replies.map((r) {
            if (r.id == cardId) {
              return r.copyWith(imageUrl: imageUrl, isLoadingImage: false);
            }
            return r;
          }).toList();
        });

        _showSuccessSnackbar(context.l10n.imageGenerated);
      }
    } catch (e) {
      _showErrorSnackbar(context.l10n.serverError);
      setState(() {
        _replies = _replies.map((r) {
          if (r.id == cardId) {
            return r.copyWith(isLoadingImage: false);
          }
          return r;
        }).toList();
      });
    }
  }

  void _toggleRefine(String id) {
    setState(() {
      _replies = _replies.map((r) {
        if (r.id == id) {
          return r.copyWith(isRefining: !r.isRefining);
        }
        return r;
      }).toList();
    });
  }

  void _handleFeedbackChange(String id, String text) {
    setState(() {
      _feedbackInputs[id] = text;
    });
  }

  Future<void> _toggleLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getString('lang') ?? 'en';
    final next = current == 'en' ? 'ka' : 'en';

    await prefs.setString('lang', next);
    MyApp.setLocale(context, Locale(next));
  }

  // --- Widget Builders ---
  Widget _buildLogoutButton(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;

    return Positioned(
      top: 16,
      left: 16,
      child: SlideTransition(
        position: _slideAnimation,
        child: GestureDetector(
          onTap: _logout,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 12 : 16,
              vertical: isSmallScreen ? 8 : 10,
            ),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.red.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.logout,
                  size: isSmallScreen ? 16 : 18,
                  color: Colors.red,
                ),
                if (!isSmallScreen) ...[
                  SizedBox(width: 6),
                  Text(
                    context.l10n.logout,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSwitcher(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;

    return Positioned(
      top: 16,
      right: 16,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          constraints: BoxConstraints(maxWidth: isSmallScreen ? 140 : 160),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
                spreadRadius: -5,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Material(
              color: Colors.white,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLangButton('🇬🇪 GEO', 'ka', isSmallScreen),
                  Container(width: 1, color: const Color(0xFFE5E7EB)),
                  _buildLangButton('🇺🇸 ENG', 'en', isSmallScreen),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLangButton(String label, String lang, bool isSmallScreen) {
    final currentLocale = Localizations.localeOf(context);
    final isSelected = currentLocale.languageCode == lang;

    return Expanded(
      child: GestureDetector(
        onTap: _toggleLanguage,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 10 : 12),
          constraints: BoxConstraints(minWidth: 60),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4F46E5) : Colors.transparent,
            borderRadius: BorderRadius.only(
              topLeft: label.contains('GEO')
                  ? const Radius.circular(16)
                  : Radius.zero,
              bottomLeft: label.contains('GEO')
                  ? const Radius.circular(16)
                  : Radius.zero,
              topRight: label.contains('ENG')
                  ? const Radius.circular(16)
                  : Radius.zero,
              bottomRight: label.contains('ENG')
                  ? const Radius.circular(16)
                  : Radius.zero,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: isSmallScreen ? 12 : 13,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : const Color(0xFF4B5563),
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Widget _buildOutputLanguageSelector(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;

    return ScaleTransition(
      scale: _slideController,
      child: Container(
        padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF9FAFB), Color(0xFFF3F4F6)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    context.l10n.outputLabel,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937),
                      letterSpacing: -0.3,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
              SizedBox(width: isSmallScreen ? 8 : 12),
              Container(
                constraints: BoxConstraints(
                  maxWidth: isSmallScreen ? 140 : 160,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: _buildOutputLangButton(
                        '🇬🇪',
                        'Georgian',
                        isSmallScreen,
                      ),
                    ),
                    SizedBox(width: isSmallScreen ? 8 : 12),
                    Flexible(
                      child: _buildOutputLangButton(
                        '🇺🇸',
                        'English',
                        isSmallScreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOutputLangButton(String label, String lang, bool isSmallScreen) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: isSmallScreen ? 50 : 60,
        maxWidth: isSmallScreen ? 65 : 75,
      ),
      child: GestureDetector(
        onTap: () {
          setState(() => _outputLang = lang);
          _savePreference('output_lang', lang);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 10 : 12,
            vertical: isSmallScreen ? 6 : 8,
          ),
          decoration: BoxDecoration(
            color: _outputLang == lang ? const Color(0xFF4F46E5) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _outputLang == lang
                  ? const Color(0xFF4F46E5)
                  : const Color(0xFFD1D5DB),
              width: 2,
            ),
            boxShadow: _outputLang == lang
                ? [
                    BoxShadow(
                      color: const Color(0xFF4F46E5).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: isSmallScreen ? 13 : 14,
              fontWeight: FontWeight.w600,
              color: _outputLang == lang
                  ? Colors.white
                  : const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildReplyCard(ReplyCard card, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
          .animate(
            CurvedAnimation(parent: _slideController, curve: Curves.easeOut),
          ),
      child: Container(
        margin: EdgeInsets.only(bottom: isSmallScreen ? 16 : 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE0E7FF), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 25,
              offset: const Offset(0, 10),
              spreadRadius: -5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.all(isSmallScreen ? 18 : 22),
              child: Stack(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: 300),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Text(
                        card.text,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 15 : 17,
                          color: const Color(0xFF1F2937),
                          height: 1.7,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: card.text));
                        _showSuccessSnackbar(context.l10n.copiedToClipboard);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF818CF8), Color(0xFF8B5CF6)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF818CF8).withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.content_copy_rounded,
                          size: isSmallScreen ? 18 : 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (card.imageUrl != null)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: isSmallScreen ? 250 : 300,
                  minHeight: 150,
                ),
                child: ClipRect(
                  child: Image.network(
                    card.imageUrl!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 200,
                        alignment: Alignment.center,
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                          color: const Color(0xFF818CF8),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        color: const Color(0xFFF3F4F6),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red.shade400,
                              size: 40,
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'Failed to load image',
                                style: TextStyle(color: Colors.red.shade600),
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 18 : 22,
                vertical: isSmallScreen ? 14 : 18,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF9FAFB), Color(0xFFF3F4F6)],
                ),
                border: Border(
                  top: BorderSide(color: const Color(0xFFE5E7EB), width: 2),
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: isSmallScreen ? 8 : 12),
                      child: _buildActionButton(
                        context,
                        icon: Icons.palette_rounded,
                        text: card.imageUrl != null
                            ? context.l10n.regenerateImage
                            : context.l10n.createMeme,
                        color: const Color(0xFF8B5CF6),
                        onTap: () => _handleGenerateImage(card.id),
                        isSmallScreen: isSmallScreen,
                        isLoading: card.isLoadingImage,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: isSmallScreen ? 8 : 12),
                      child: _buildActionButton(
                        context,
                        icon: Icons.auto_fix_high_rounded,
                        text: context.l10n.refine,
                        color: const Color(0xFF4F46E5),
                        onTap: () => _toggleRefine(card.id),
                        isSmallScreen: isSmallScreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (card.isRefining)
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 18 : 22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
                  ),
                  border: Border(
                    top: BorderSide(color: const Color(0xFFC7D2FE), width: 2),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: 120),
                      child: TextField(
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: context.l10n.refinePlaceholder,
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          hintStyle: TextStyle(
                            color: const Color(0xFF9CA3AF),
                            fontSize: isSmallScreen ? 14 : 15,
                          ),
                        ),
                        style: TextStyle(
                          fontSize: isSmallScreen ? 15 : 16,
                          color: const Color(0xFF1F2937),
                        ),
                        onChanged: (value) =>
                            _handleFeedbackChange(card.id, value),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _handleRefine(card.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                          padding: EdgeInsets.symmetric(
                            vertical: isSmallScreen ? 16 : 18,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 6,
                          shadowColor: const Color(0xFF4F46E5).withOpacity(0.4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.auto_awesome_rounded, size: 20),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                context.l10n.generateNewVersion,
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 15 : 16,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String text,
    required Color color,
    required VoidCallback onTap,
    required bool isSmallScreen,
    bool isLoading = false,
  }) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 12 : 14,
          vertical: isSmallScreen ? 10 : 12,
        ),
        constraints: BoxConstraints(minHeight: isSmallScreen ? 44 : 48),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.15), color.withOpacity(0.1)],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            isLoading
                ? SizedBox(
                    width: isSmallScreen ? 16 : 18,
                    height: isSmallScreen ? 16 : 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  )
                : Icon(icon, size: isSmallScreen ? 18 : 20, color: color),
            SizedBox(width: isSmallScreen ? 6 : 8),
            Flexible(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final isLargeScreen = screenWidth > 700;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF4F46E5),
              const Color(0xFF7C3AED),
              const Color(0xFF9333EA),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen
                      ? 12
                      : isLargeScreen
                      ? 24
                      : 16,
                  vertical: isSmallScreen ? 12 : 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: isSmallScreen ? 50 : 60),

                    // Main Card
                    Container(
                      width: double.infinity,
                      constraints: BoxConstraints(maxWidth: 650),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          isLargeScreen ? 32 : 28,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.35),
                            blurRadius: 60,
                            offset: const Offset(0, 20),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                         PremiumHeader(count: _count),
                          

                         
                          Padding(
                            padding: EdgeInsets.all(
                              isLargeScreen
                                  ? 32
                                  : isSmallScreen
                                  ? 20
                                  : 28,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Output Language Selector
                                _buildOutputLanguageSelector(context),

                                const SizedBox(height: 28),

                                // Image Uploader (გამოყოფილი ვიჯეტი)
                                ImageUploader(
                                  selectedImage: _selectedImage,
                                  onImageSelected: _handleImageSelected,
                                  onImageCleared: _handleImageCleared,
                                  imagePickerService: _imagePickerService,
                                  showSuccessSnackbar: _showSuccessSnackbar,
                                  showErrorSnackbar: _showErrorSnackbar,
                                  pickPhotoText: context.l10n.uploadBtn,
                                  tapToSelectPhotoText: context.l10n.tapToSelectPhoto,
                                  photoSelectedText: context.l10n.photoSelected,
                                  photoCapturedText: context.l10n.photoCaptured,
                                  imagePickerErrorText: context.l10n.imagePickerError,
                                ),

                                const SizedBox(height: 28),

                                
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: 200),
                                  child: SingleChildScrollView(
                                    physics: const BouncingScrollPhysics(),
                                    child: TextField(
                                      maxLines: null,
                                      decoration: InputDecoration(
                                        hintText: _selectedImage != null
                                            ? context.l10n.placeholderContext
                                            : context.l10n.placeholderNoImage,
                                        filled: true,
                                        fillColor: const Color(0xFFF9FAFB),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                        contentPadding: const EdgeInsets.all(
                                          20,
                                        ),
                                        hintStyle: TextStyle(
                                          color: const Color(0xFF9CA3AF),
                                          fontSize: isSmallScreen ? 15 : 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      style: TextStyle(
                                        fontSize: isSmallScreen ? 16 : 17,
                                        color: const Color(0xFF1F2937),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      onChanged: (value) =>
                                          _description = value,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 28),

                                // Tone Selector Label
                                Row(
                                  children: [
                                    Icon(
                                      Icons.tune_rounded,
                                      color: const Color(0xFF4F46E5),
                                      size: isSmallScreen ? 20 : 22,
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        context.l10n.selectTone,
                                        style: TextStyle(
                                          fontSize: isSmallScreen ? 16 : 18,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1F2937),
                                          letterSpacing: -0.3,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                
                                ToneSelector(
                                  selectedTone: _tone,
                                  onToneSelected: _handleToneSelected,
                                  getToneText: _getToneText,
                                  tones: _tones,
                                  animation: _slideController,
                                ),

                                const SizedBox(height: 32),

                                // Generate Button
                                ElevatedButton(
                                  onPressed: _loading || _description.isEmpty
                                      ? null
                                      : _handleSubmit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF4F46E5),
                                    disabledBackgroundColor: const Color(
                                      0xFF9CA3AF,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      vertical: isLargeScreen ? 22 : 20,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    elevation: 8,
                                    shadowColor: const Color(
                                      0xFF4F46E5,
                                    ).withOpacity(0.5),
                                  ),
                                  child: _loading
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              height: isSmallScreen ? 22 : 24,
                                              width: isSmallScreen ? 22 : 24,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(Colors.white),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              context.l10n.processing,
                                              style: TextStyle(
                                                fontSize: isLargeScreen
                                                    ? 18
                                                    : isSmallScreen
                                                    ? 16
                                                    : 17,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        )
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.auto_awesome_rounded,
                                              size: isSmallScreen ? 22 : 24,
                                            ),
                                            const SizedBox(width: 12),
                                            Flexible(
                                              child: Text(
                                                context.l10n.generateBtn,
                                                style: TextStyle(
                                                  fontSize: isLargeScreen
                                                      ? 18
                                                      : isSmallScreen
                                                      ? 16
                                                      : 17,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.3,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),

                                // Suggestions Section
                                if (_replies.isNotEmpty) ...[
                                  const SizedBox(height: 36),
                                  Row(
                                    children: [
                                      Container(
                                        height: 4,
                                        width: 40,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFF4F46E5),
                                              Color(0xFF8B5CF6),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Flexible(
                                        child: Text(
                                          context.l10n.suggestions
                                              .toUpperCase(),
                                          style: TextStyle(
                                            fontSize: isSmallScreen ? 12 : 13,
                                            fontWeight: FontWeight.w800,
                                            color: const Color(0xFF9CA3AF),
                                            letterSpacing: 1.5,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: _replies
                                        .map(
                                          (card) =>
                                              _buildReplyCard(card, context),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: isSmallScreen ? 60 : 80),
                  ],
                ),
              ),

              
              _buildLogoutButton(context),

              
              _buildLanguageSwitcher(context),
            ],
          ),
        ),
      ),
    );
  }
}