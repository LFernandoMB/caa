import 'package:image_picker/image_picker.dart';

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

    // Mantemos o caminho retornado pelo seletor para evitar dependencias
    // nativas extras no Android. Isso simplifica o build e continua
    // permitindo persistir a referencia da imagem escolhida.
    return image.path;
  }
}
