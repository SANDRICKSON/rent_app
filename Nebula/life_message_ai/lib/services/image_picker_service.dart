// lib/services/image_picker_service.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:life_message_ai/l10n/l10n.dart';

class ImagePickerResult {
  final File file;
  final ImageSource source;
  
  ImagePickerResult({required this.file, required this.source});
}

class ImagePickerService {
  final ImagePicker _picker = ImagePicker();

  Future<ImagePickerResult?> pickImage(BuildContext context) async {
    try {
      final ImageSource? source = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) {
          final screenWidth = MediaQuery.of(context).size.width;
          final isSmallScreen = screenWidth < 400;
          
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(isSmallScreen ? 20 : 24),
                topRight: Radius.circular(isSmallScreen ? 20 : 24),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 20,
                  offset: Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Text(
                        context.l10n.selectPhotoSource,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 18 : 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    
                    // Camera Option
                    Container(
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Color(0xFFE5E7EB), width: 2),
                      ),
                      child: ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Color(0xFFEEF2FF),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.camera_alt, color: Color(0xFF4F46E5)),
                        ),
                        title: Text(
                          context.l10n.takePhoto,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: isSmallScreen ? 15 : 16,
                          ),
                        ),
                        subtitle: Text(
                          context.l10n.takePhotoDesc,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 13 : 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        onTap: () => Navigator.pop(context, ImageSource.camera),
                      ),
                    ),
                    
                    // Gallery Option
                    Container(
                      margin: EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Color(0xFFE5E7EB), width: 2),
                      ),
                      child: ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Color(0xFFEEF2FF),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.photo_library, color: Color(0xFF4F46E5)),
                        ),
                        title: Text(
                          context.l10n.chooseFromGallery,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: isSmallScreen ? 15 : 16,
                          ),
                        ),
                        subtitle: Text(
                          context.l10n.chooseFromGalleryDesc,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 13 : 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        onTap: () => Navigator.pop(context, ImageSource.gallery),
                      ),
                    ),
                    
                    // Cancel Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFF3F4F6),
                          foregroundColor: Color(0xFF6B7280),
                          elevation: 0,
                          minimumSize: Size(double.infinity, isSmallScreen ? 48 : 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          side: BorderSide(color: Color(0xFFD1D5DB), width: 1),
                        ),
                        child: Text(
                          context.l10n.cancel,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 15 : 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    
                    SizedBox(height: isSmallScreen ? 8 : 16),
                  ],
                ),
              ),
            ),
          );
        },
      );

      if (source != null) {
        final XFile? image = await _picker.pickImage(
          source: source,
          imageQuality: 90,
          maxWidth: 1440,
        );
        
        if (image != null) {
          return ImagePickerResult(
            file: File(image.path),
            source: source,
          );
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image: $e');
    }
  }
}