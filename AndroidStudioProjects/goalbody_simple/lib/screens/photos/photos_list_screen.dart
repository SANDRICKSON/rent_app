import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../providers/app_providers.dart';
import '../../models/photo.dart';
import 'add_photo_screen.dart';

class PhotosListScreen extends ConsumerStatefulWidget {
  const PhotosListScreen({super.key});

  @override
  ConsumerState<PhotosListScreen> createState() => _PhotosListScreenState();
}

class _PhotosListScreenState extends ConsumerState<PhotosListScreen> {
  bool _isLoading = false;

  Future<void> _addPhoto() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddPhotoScreen(),
      ),
    );

    if (result == true) {
      ref.invalidate(photosProvider);
    }
  }

  Future<void> _deletePhoto(String photoId) async {
    final photosBox = Hive.box<Photo>('photos');
    final photoIndex = photosBox.values.toList().indexWhere((p) => p.id == photoId);
    
    if (photoIndex != -1) {
      await photosBox.deleteAt(photoIndex);
      ref.invalidate(photosProvider);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ფოტო წაიშალა'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final photos = ref.watch(photosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('პროგრესის ფოტოები'),
        centerTitle: true,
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: photos.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.photo_library,
                            size: 80,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'ჯერ არ არის ფოტოები',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'დაამატეთ პირველი ფოტო',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: photos.length,
                      itemBuilder: (context, index) {
                        final photo = photos[index];
                        return _buildPhotoCard(photo);
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addPhoto,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('ფოტოს დამატება'),
        backgroundColor: Colors.blue.shade800,
      ),
    );
  }

  Widget _buildPhotoCard(Photo photo) {
    return Dismissible(
      key: Key(photo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('ფოტოს წაშლა'),
            content: const Text('დარწმუნებული ხართ, რომ გსურთ ამ ფოტოს წაშლა?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('გაუქმება'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('წაშლა', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) => _deletePhoto(photo.id),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(photo.imagePath),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Icon(Icons.broken_image, size: 50),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.8),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
                child: Text(
                  _formatDate(photo.date),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}