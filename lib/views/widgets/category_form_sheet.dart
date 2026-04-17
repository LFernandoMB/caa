import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';

import '../../models/category_model.dart';
import '../../providers/category_provider.dart';
import '../../services/image_picker_service.dart';
import '../../utils/app_palette.dart';
import 'image_picker_field.dart';

class CategoryFormSheet extends StatefulWidget {
  const CategoryFormSheet({
    this.category,
    super.key,
  });

  final CategoryModel? category;

  static Future<String?> show(
    BuildContext context, {
    CategoryModel? category,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CategoryFormSheet(category: category),
    );
  }

  @override
  State<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late Color _selectedColor;
  String? _imagePath;
  bool _isSaving = false;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _selectedColor = Color(
      widget.category?.colorValue ?? AppPalette.categoryColors.first.value,
    );
    _imagePath = widget.category?.imagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + viewInsets.bottom),
      child: Material(
        color: const Color(0xFFF7FAFF),
        borderRadius: BorderRadius.circular(32),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEditing ? 'Editar categoria' : 'Nova categoria',
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ImagePickerField(
                  label: 'Imagem da categoria',
                  folder: StoredImageFolder.categories,
                  imagePath: _imagePath,
                  onImageChanged: (value) => setState(() => _imagePath = value),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nome da categoria',
                    hintText: 'Ex: Rotina, Sentimentos, Alimentacao',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o nome da categoria.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Text('Cor da categoria', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final color in AppPalette.categoryColors)
                      _ColorBubble(
                        color: color,
                        isSelected: color.value == _selectedColor.value,
                        onTap: () => setState(() => _selectedColor = color),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _openColorPicker,
                  icon: const Icon(Icons.palette_outlined),
                  label: const Text('Abrir seletor de cores'),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isEditing ? 'Salvar alteracoes' : 'Salvar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openColorPicker() async {
    final selected = await showDialog<Color>(
      context: context,
      builder: (context) {
        var tempColor = _selectedColor;

        return AlertDialog(
          title: const Text('Escolha uma cor'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: _selectedColor,
              onColorChanged: (value) => tempColor = value,
              enableAlpha: false,
              displayThumbColor: true,
              labelTypes: const [],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fechar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(tempColor),
              child: const Text('Aplicar'),
            ),
          ],
        );
      },
    );

    if (selected != null && mounted) {
      setState(() => _selectedColor = selected);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    final provider = context.read<CategoryProvider>();
    final trimmedName = _nameController.text.trim();
    String? result;

    if (_isEditing) {
      final success = await provider.updateCategory(
        widget.category!.copyWith(
          name: trimmedName,
          colorValue: _selectedColor.value,
          imagePath: _imagePath,
          clearImagePath: _imagePath == null,
        ),
      );
      result = success ? 'updated' : null;
    } else {
      final created = await provider.createCategory(
        name: trimmedName,
        colorValue: _selectedColor.value,
        imagePath: _imagePath,
      );
      result = created != null ? 'created' : null;
    }

    if (!mounted) {
      return;
    }

    setState(() => _isSaving = false);

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Falha ao salvar categoria.'),
        ),
      );
      return;
    }

    Navigator.of(context).pop(result);
  }
}

class _ColorBubble extends StatelessWidget {
  const _ColorBubble({
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? Colors.black87 : Colors.white,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: isSelected
            ? const Icon(Icons.check_rounded, color: Colors.white)
            : null,
      ),
    );
  }
}
