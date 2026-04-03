// lib/widgets/profile_image_picker.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';

class ProfileImagePicker extends StatelessWidget {
  final VoidCallback onImageSelected;
  final VoidCallback onImageUploaded;

  const ProfileImagePicker({
    super.key,
    required this.onImageSelected,
    required this.onImageUploaded,
  });

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: const Text(
              'Change Profile Picture',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Gallery option
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.photo_library, color: Colors.blue),
            ),
            title: const Text('Choose from Gallery'),
            subtitle: const Text('Select an image from your gallery'),
            onTap: () async {
              final success = await profileProvider.pickImageFromGallery();
              if (success && context.mounted) {
                onImageSelected();
                Navigator.pop(context);
              } else if (context.mounted && profileProvider.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(profileProvider.error!),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),

          // Camera option
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.camera_alt, color: Colors.purple),
            ),
            title: const Text('Take a Photo'),
            subtitle: const Text('Use camera to take a new photo'),
            onTap: () async {
              final success = await profileProvider.pickImageFromCamera();
              if (success && context.mounted) {
                onImageSelected();
                Navigator.pop(context);
              } else if (context.mounted && profileProvider.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(profileProvider.error!),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),

          // Remove option
          if (profileProvider.hasImage)
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.delete, color: Colors.red),
              ),
              title: const Text(
                'Remove Picture',
                style: TextStyle(color: Colors.red),
              ),
              subtitle: Text(
                'Use default avatar',
                style: TextStyle(color: Colors.red.withValues(alpha: 0.7)),
              ),
              onTap: () {
                profileProvider.removeImage();
                onImageSelected();
                Navigator.pop(context);
              },
            ),

          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
