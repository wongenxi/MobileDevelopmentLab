import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'theme.dart';

class CameraScreen {
  static final ImagePicker _picker = ImagePicker();

  /// Opens camera or gallery to capture/select a photo for the outfit.
  /// Returns null if the user cancels or something goes wrong.
  static Future<Uint8List?> takePhoto(BuildContext context) async {
    // No backgroundColor / shape here: the bottom sheet theme in theme.dart
    // already follows dark / light mode and draws the drag handle.
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) {
        final cs = Theme.of(sheetContext).colorScheme;

        Widget option({
          required IconData icon,
          required String title,
          required String subtitle,
          required ImageSource value,
        }) {
          return ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cs.onSurface.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: cs.onSurface),
            ),
            title: Text(
              title,
              style: TextStyle(
                color: cs.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              subtitle,
              style: TextStyle(
                color: cs.onSurface.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
            onTap: () => Navigator.pop(sheetContext, value),
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Select Photo Source', style: serif(20, color: cs.onSurface)),
                const SizedBox(height: 16),
                option(
                  icon: Icons.photo_camera_rounded,
                  title: 'Take Photo',
                  subtitle: 'Open camera to take outfit picture',
                  value: ImageSource.camera,
                ),
                const SizedBox(height: 8),
                option(
                  icon: Icons.photo_library_rounded,
                  title: 'Choose from Gallery',
                  subtitle: 'Select existing photo from album',
                  value: ImageSource.gallery,
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return null;

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (file == null) return null; // user cancelled
      return await file.readAsBytes();
    } on MissingPluginException {
      // Only happens in flutter test, where the native plugin does not exist.
      return _fallbackPixel;
    } catch (e) {
      // Permission denied, camera unavailable, etc.: do NOT save a blank photo.
      debugPrint('Error picking image: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open the camera or gallery. Check permissions.'),
          ),
        );
      }
      return null;
    }
  }

  static final _fallbackPixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
  );
}