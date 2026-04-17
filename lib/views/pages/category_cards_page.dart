import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/card_provider.dart';
import '../../providers/category_provider.dart';
import '../widgets/adaptive_image.dart';
import '../widgets/communication_card_tile.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/page_background.dart';
import 'category_details_page.dart';

class CategoryCardsPage extends StatefulWidget {
  const CategoryCardsPage({
    required this.categoryId,
    super.key,
  });

  final int categoryId;

  @override
  State<CategoryCardsPage> createState() => _CategoryCardsPageState();
}

class _CategoryCardsPageState extends State<CategoryCardsPage> {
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
    final cardsProvider = context.watch<CardProvider>();

    if (category == null) {
      return const Scaffold(
        body: Center(child: Text('Categoria nao encontrada.')),
      );
    }

    final cards = cardsProvider.cardsForCategory(widget.categoryId);
    final selectedCard = cardsProvider.selectedCardForCategory(widget.categoryId);
    final categoryColor = Color(category.colorValue);

    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        actions: [
          IconButton(
            tooltip: 'Gerenciar categoria',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CategoryDetailsPage(categoryId: widget.categoryId),
                ),
              );
            },
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: PageBackground(
        child: SafeArea(
          child: cardsProvider.isCategoryLoading(widget.categoryId)
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Hero(
                                  tag: 'category-${category.id}',
                                  child: Container(
                                    width: 62,
                                    height: 62,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: categoryColor.withValues(alpha: 0.18),
                                    ),
                                    child: AdaptiveImage(
                                      imagePath: category.imagePath,
                                      borderRadius: BorderRadius.circular(20),
                                      placeholder: Icon(
                                        Icons.style_rounded,
                                        color: categoryColor,
                                        size: 30,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Toque em um cartao',
                                        style:
                                            Theme.of(context).textTheme.titleLarge,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'A selecao fica destacada e apenas um cartao pode permanecer ativo.',
                                        style:
                                            Theme.of(context).textTheme.bodyLarge,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (selectedCard != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: categoryColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  'Selecionado: ${selectedCard.text}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(color: categoryColor),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: cards.isEmpty
                          ? EmptyStateView(
                              title: 'Sem cards nesta categoria',
                              message:
                                  'Voce pode adicionar novos cartoes pela area de configuracao desta categoria.',
                              icon: Icons.add_box_outlined,
                              action: FilledButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => CategoryDetailsPage(
                                        categoryId: widget.categoryId,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('Gerenciar categoria'),
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: _crossAxisCount(context),
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                mainAxisExtent: 230,
                              ),
                              itemCount: cards.length,
                              itemBuilder: (context, index) {
                                final card = cards[index];

                                return CommunicationCardTile(
                                  card: card,
                                  categoryColor: categoryColor,
                                  isSelected: cardsProvider
                                          .selectedCardIdForCategory(widget.categoryId) ==
                                      card.id,
                                  onTap: () => cardsProvider.selectCard(
                                    categoryId: widget.categoryId,
                                    cardId: card.id!,
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  int _crossAxisCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width >= 1100) {
      return 4;
    }
    if (width >= 760) {
      return 3;
    }
    return 2;
  }
}
