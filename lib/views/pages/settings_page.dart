import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/category_provider.dart';
import '../widgets/category_form_sheet.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/page_background.dart';
import 'category_details_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();
    final categories = provider.categories;

    return Scaffold(
      appBar: AppBar(title: const Text('Configuracoes')),
      body: PageBackground(
        child: SafeArea(
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : categories.isEmpty
                  ? EmptyStateView(
                      title: 'Nenhuma categoria criada',
                      message:
                          'Crie sua primeira categoria para montar os cards de comunicacao.',
                      icon: Icons.settings_suggest_outlined,
                      action: FilledButton.icon(
                        onPressed: () => _openCategorySheet(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Criar nova categoria'),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final categoryColor = Color(category.colorValue);

                        return Card(
                          child: ListTile(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      CategoryDetailsPage(categoryId: category.id!),
                                ),
                              );
                            },
                            contentPadding: const EdgeInsets.all(18),
                            leading: Hero(
                              tag: 'category-${category.id}',
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: categoryColor.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Icon(
                                  Icons.category_rounded,
                                  color: categoryColor,
                                ),
                              ),
                            ),
                            title: Text(category.name),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                'Toque em editar para personalizar a categoria e seus cards.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            trailing: IconButton.filledTonal(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        CategoryDetailsPage(categoryId: category.id!),
                                  ),
                                );
                              },
                              tooltip: 'Editar categoria',
                              icon: const Icon(Icons.edit_outlined),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: FilledButton.icon(
          onPressed: () => _openCategorySheet(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Criar nova categoria'),
        ),
      ),
    );
  }

  Future<void> _openCategorySheet(BuildContext context) async {
    final result = await CategoryFormSheet.show(context);

    if (!context.mounted || result == null) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == 'created'
              ? 'Categoria criada com sucesso.'
              : 'Categoria atualizada com sucesso.',
        ),
      ),
    );
  }
}
