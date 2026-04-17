import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/communication_card_model.dart';
import '../../providers/card_provider.dart';
import '../../providers/category_provider.dart';
import '../widgets/adaptive_image.dart';
import '../widgets/card_form_sheet.dart';
import '../widgets/category_form_sheet.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/page_background.dart';

class CategoryDetailsPage extends StatefulWidget {
  const CategoryDetailsPage({
    required this.categoryId,
    super.key,
  });

  final int categoryId;

  @override
  State<CategoryDetailsPage> createState() => _CategoryDetailsPageState();
}

class _CategoryDetailsPageState extends State<CategoryDetailsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CardProvider>().loadCardsForCategory(widget.categoryId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final category = context.watch<CategoryProvider>().findById(widget.categoryId);
    final cardProvider = context.watch<CardProvider>();

    if (category == null) {
      return const Scaffold(
        body: Center(child: Text('Categoria nao encontrada.')),
      );
    }

    final categoryColor = Color(category.colorValue);
    final cards = cardProvider.cardsForCategory(widget.categoryId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar categoria'),
        actions: [
          IconButton(
            tooltip: 'Editar categoria',
            onPressed: () => _openCategoryEdit(context),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: PageBackground(
        child: SafeArea(
          child: cardProvider.isCategoryLoading(widget.categoryId)
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                      sliver: SliverToBoxAdapter(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Hero(
                                    tag: 'category-${category.id}',
                                    child: Container(
                                      width: 78,
                                      height: 78,
                                      decoration: BoxDecoration(
                                        color: categoryColor.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      child: AdaptiveImage(
                                        imagePath: category.imagePath,
                                        borderRadius: BorderRadius.circular(24),
                                        placeholder: Icon(
                                          Icons.category_rounded,
                                          size: 38,
                                          color: categoryColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          category.name,
                                          style:
                                              Theme.of(context).textTheme.headlineSmall,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Ajuste nome, imagem, cor e mantenha os cards organizados nesta tela.',
                                          style:
                                              Theme.of(context).textTheme.bodyLarge,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              OutlinedButton.icon(
                                onPressed: () => _openCategoryEdit(context),
                                icon: const Icon(Icons.palette_outlined),
                                label: const Text('Editar nome, cor e imagem'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          'Cards da categoria',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                    if (cards.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyStateView(
                          title: 'Ainda nao existem cards',
                          message:
                              'Use o botao abaixo para adicionar o primeiro cartao desta categoria.',
                          icon: Icons.style_outlined,
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final card = cards[index];

                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: index == cards.length - 1 ? 0 : 12,
                                ),
                                child: Card(
                                  child: ListTile(
                                    onTap: () => _openCardSheet(context, card: card),
                                    contentPadding: const EdgeInsets.all(16),
                                    leading: SizedBox(
                                      width: 56,
                                      height: 56,
                                      child: AdaptiveImage(
                                        imagePath: card.imagePath,
                                        borderRadius: BorderRadius.circular(18),
                                        placeholder: Container(
                                          decoration: BoxDecoration(
                                            color:
                                                categoryColor.withValues(alpha: 0.14),
                                            borderRadius: BorderRadius.circular(18),
                                          ),
                                          child: Icon(
                                            Icons
                                                .photo_size_select_large_outlined,
                                            color: categoryColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                    title: Text(card.text),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        'Toque para editar imagem, texto ou excluir.',
                                        style:
                                            Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ),
                                    trailing:
                                        const Icon(Icons.chevron_right_rounded),
                                  ),
                                ),
                              );
                            },
                            childCount: cards.length,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: FilledButton.icon(
          onPressed: () => _openCardSheet(context),
          icon: const Icon(Icons.add_box_outlined),
          label: const Text('Adicionar cartao'),
        ),
      ),
    );
  }

  Future<void> _openCategoryEdit(BuildContext context) async {
    final category = context.read<CategoryProvider>().findById(widget.categoryId);
    if (category == null) {
      return;
    }

    final result = await CategoryFormSheet.show(
      context,
      category: category,
    );

    if (!context.mounted || result == null) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Categoria atualizada com sucesso.')),
    );
  }

  Future<void> _openCardSheet(
    BuildContext context, {
    CommunicationCardModel? card,
  }) async {
    final result = await CardFormSheet.show(
      context,
      categoryId: widget.categoryId,
      card: card,
    );

    if (!context.mounted || result == null) {
      return;
    }

    final message = switch (result) {
      'created' => 'Cartao criado com sucesso.',
      'updated' => 'Cartao atualizado com sucesso.',
      'deleted' => 'Cartao excluido com sucesso.',
      _ => 'Operacao concluida.',
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
