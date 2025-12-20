// lib/widgets/image_uploader.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:life_message_ai/services/image_picker_service.dart';

class ImageUploader extends StatefulWidget {
  final File? selectedImage;
  final Function(File?) onImageSelected;
  final Function onImageCleared;
  final ImagePickerService imagePickerService;
  final Function(String) showSuccessSnackbar;
  final Function(String) showErrorSnackbar;
  final String pickPhotoText;
  final String tapToSelectPhotoText;
  final String photoSelectedText;
  final String photoCapturedText;
  final String imagePickerErrorText;

  const ImageUploader({
    Key? key,
    required this.selectedImage,
    required this.onImageSelected,
    required this.onImageCleared,
    required this.imagePickerService,
    required this.showSuccessSnackbar,
    required this.showErrorSnackbar,
    required this.pickPhotoText,
    required this.tapToSelectPhotoText,
    required this.photoSelectedText,
    required this.photoCapturedText,
    required this.imagePickerErrorText,
  }) : super(key: key);

  @override
  State<ImageUploader> createState() => _ImageUploaderState();
}

class _ImageUploaderState extends State<ImageUploader>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final result = await widget.imagePickerService.pickImage(context);

      if (result != null) {
        widget.onImageSelected(result.file);

        final successMessage = result.source == ImageSource.camera
            ? widget.photoCapturedText
            : widget.photoSelectedText;
        widget.showSuccessSnackbar(successMessage);
      }
    } catch (e) {
      widget.showErrorSnackbar(widget.imagePickerErrorText);
    }
  }

  void _clearImage() {
    widget.onImageCleared();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final isLargeScreen = screenWidth > 600;

    return ScaleTransition(
      scale: _pulseAnimation,
      child: GestureDetector(
        onTap: _pickImage,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: isLargeScreen ? 200 : isSmallScreen ? 140 : 170,
            maxHeight: isLargeScreen ? 220 : isSmallScreen ? 160 : 190,
          ),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF818CF8), width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4F46E5).withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: widget.selectedImage != null
                ? _buildImagePreview(isSmallScreen)
                : _buildUploadPlaceholder(isSmallScreen, isLargeScreen),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview(bool isSmallScreen) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.file(
              widget.selectedImage!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFFF3F4F6),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red.shade400,
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Failed to load image',
                          style: TextStyle(color: Colors.red.shade600),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap: _clearImage,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadPlaceholder(bool isSmallScreen, bool isLargeScreen) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.camera_alt_rounded,
          size: isLargeScreen ? 56 : isSmallScreen ? 44 : 52,
          color: const Color(0xFF4F46E5),
        ),
        SizedBox(height: isSmallScreen ? 8 : 12),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            widget.pickPhotoText,
            style: TextStyle(
              fontSize: isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF4F46E5),
              letterSpacing: -0.3,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),
        if (!isSmallScreen) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              widget.tapToSelectPhotoText,
              style: TextStyle(
                fontSize: 14,
                color: const Color(0xFF6B7280).withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ],
    );
  }
}