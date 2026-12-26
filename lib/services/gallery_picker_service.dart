import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/wallpaper_item.dart';
import '../screens/photo_editor_screen.dart';

/// Opens the device gallery (or browser file chooser on Web) and launches
/// the full PrismWall PhotoEditorScreen with the chosen image bytes.
class GalleryPickerService {
  GalleryPickerService._();

  static final ImagePicker _picker = ImagePicker();

  static Future<void> pickAndEdit(BuildContext context) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2160,
        maxHeight: 3840,
        imageQuality: 92,
      );
      if (file == null || !context.mounted) return;
      final bytes = await file.readAsBytes();
      if (!context.mounted) return;
      final defaultTitle = _cleanTitle(file.name);
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PhotoEditorScreen(
            imageBytes: bytes,
            initialTitle: defaultTitle,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open gallery: $e')),
      );
    }
  }

  static Future<void> editExisting(
    BuildContext context,
    WallpaperItem item,
  ) async {
    if (item.imageBytes == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PhotoEditorScreen(
          imageBytes: item.imageBytes!,
          initialTitle: item.title,
          existingItem: item,
        ),
      ),
    );
  }

  static String _cleanTitle(String rawName) {
    final noExt = rawName.replaceFirst(RegExp(r'\.[^.]+$'), '');
    final cleaned = noExt.replaceAll(RegExp(r'[_-]+'), ' ').trim();
    if (cleaned.isEmpty || cleaned.length > 26) return 'My Wallpaper';
    return cleaned;
  }
}
