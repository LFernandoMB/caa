import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum StoredImageFolder { categories, cards }

class ImagePickerService {
  ImagePickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<String?> pickAndPersistImage(StoredImageFolder folder) async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
      maxWidth: 1800,
    );

    if (image == null) {
      return null;
    }

    final baseDirectory = await getApplicationDocumentsDirectory();
    final targetDirectory = Directory(
      p.join(baseDirectory.path, 'caa_media', folder.name),
    );

    if (!await targetDirectory.exists()) {
      await targetDirectory.create(recursive: true);
    }

    final extension = p.extension(image.path).isEmpty
        ? '.jpg'
        : p.extension(image.path);
    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}_${folder.name}$extension';
    final persistedFile = await File(image.path).copy(
      p.join(targetDirectory.path, fileName),
    );

    return persistedFile.path;
  }
}
