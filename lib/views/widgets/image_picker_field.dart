import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/image_picker_service.dart';
import 'adaptive_image.dart';

class ImagePickerField extends StatelessWidget {
  const ImagePickerField({
    required this.label,
    required this.folder,
    required this.imagePath,
    required this.onImageChanged,
    super.key,
  });

  final String label;
  final StoredImageFolder folder;
  final String? imagePath;
  final ValueChanged<String?> onImageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 180,
                child: AdaptiveImage(
                  imagePath: imagePath,
                  borderRadius: BorderRadius.circular(20),
                  placeholder: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    ),
                    child: Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 46,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                onPressed: () => _pickImage(context),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  imagePath == null ? 'Selecionar imagem' : 'Trocar imagem',
                ),
              ),
              if (imagePath != null) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => onImageChanged(null),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Remover imagem'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickImage(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final service = context.read<ImagePickerService>();
    final path = await service.pickAndPersistImage(folder);

    if (!context.mounted) {
      return;
    }

    if (path == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Nenhuma imagem foi selecionada.')),
      );
      return;
    }

    onImageChanged(path);
  }
}
