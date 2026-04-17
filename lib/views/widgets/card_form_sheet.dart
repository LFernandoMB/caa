import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/communication_card_model.dart';
import '../../providers/card_provider.dart';
import '../../services/image_picker_service.dart';
import 'image_picker_field.dart';

class CardFormSheet extends StatefulWidget {
  const CardFormSheet({
    required this.categoryId,
    this.card,
    super.key,
  });

  final int categoryId;
  final CommunicationCardModel? card;

  static Future<String?> show(
    BuildContext context, {
    required int categoryId,
    CommunicationCardModel? card,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CardFormSheet(
        categoryId: categoryId,
        card: card,
      ),
    );
  }

  @override
  State<CardFormSheet> createState() => _CardFormSheetState();
}

class _CardFormSheetState extends State<CardFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _textController;
  String? _imagePath;
  bool _isSaving = false;

  bool get _isEditing => widget.card != null;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.card?.text ?? '');
    _imagePath = widget.card?.imagePath;
  }

  @override
  void dispose() {
    _textController.dispose();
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
                        _isEditing ? 'Editar cartao' : 'Novo cartao',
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
                  label: 'Imagem do cartao',
                  folder: StoredImageFolder.cards,
                  imagePath: _imagePath,
                  onImageChanged: (value) => setState(() => _imagePath = value),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _textController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Texto do cartao',
                    hintText: 'Ex: Quero agua, Estou cansado, Quero brincar',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o texto do cartao.';
                    }
                    return null;
                  },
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
                  label: const Text('Salvar'),
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isSaving ? null : _delete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Excluir'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    final provider = context.read<CardProvider>();
    final trimmedText = _textController.text.trim();
    String? result;

    if (_isEditing) {
      final success = await provider.updateCard(
        widget.card!.copyWith(
          text: trimmedText,
          imagePath: _imagePath,
          clearImagePath: _imagePath == null,
        ),
      );
      result = success ? 'updated' : null;
    } else {
      final created = await provider.addCard(
        categoryId: widget.categoryId,
        text: trimmedText,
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
          content: Text(provider.errorMessage ?? 'Falha ao salvar cartao.'),
        ),
      );
      return;
    }

    Navigator.of(context).pop(result);
  }

  Future<void> _delete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir cartao'),
          content: const Text('Deseja excluir esse card?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Nao'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sim'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    setState(() => _isSaving = true);
    final provider = context.read<CardProvider>();
    final success = await provider.deleteCard(widget.card!);

    if (!mounted) {
      return;
    }

    setState(() => _isSaving = false);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Falha ao excluir cartao.'),
        ),
      );
      return;
    }

    Navigator.of(context).pop('deleted');
  }
}
