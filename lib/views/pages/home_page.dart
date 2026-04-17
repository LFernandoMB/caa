import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/category_provider.dart';
import '../../utils/app_routes.dart';
import '../widgets/category_grid_item.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/page_background.dart';
import 'category_cards_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();
    final categories = provider.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CAA App'),
        actions: [
          IconButton(
            tooltip: 'Configuracoes',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: PageBackground(
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : categories.isEmpty
                    ? EmptyStateView(
                        title: 'Nenhuma categoria encontrada',
                        message:
                            'Crie a primeira categoria nas configuracoes para começar a usar os cards.',
                        action: FilledButton.icon(
                          onPressed: () =>
                              Navigator.of(context).pushNamed(AppRoutes.settings),
                          icon: const Icon(Icons.settings_outlined),
                          label: const Text('Abrir configuracoes'),
                        ),
                      )
                    : CustomScrollView(
                        key: const ValueKey('categories-grid'),
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                            sliver: SliverToBoxAdapter(
                              child: Row(
                                children: [
                                  Hero(
                                    tag: 'app-logo',
                                    child: Image.asset(
                                      'assets/logo_caa.png',
                                      width: 72,
                                      height: 72,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Menu principal',
                                          style:
                                              Theme.of(context).textTheme.headlineSmall,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Escolha uma categoria para iniciar a comunicacao por cards.',
                                          style:
                                              Theme.of(context).textTheme.bodyLarge,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                            sliver: SliverLayoutBuilder(
                              builder: (context, constraints) {
                                final width = constraints.crossAxisExtent;
                                final crossAxisCount = width >= 1000
                                    ? 4
                                    : width >= 700
                                        ? 3
                                        : 2;

                                return SliverGrid(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final category = categories[index];

                                      return CategoryGridItem(
                                        category: category,
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) => CategoryCardsPage(
                                                categoryId: category.id!,
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                    childCount: categories.length,
                                  ),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 18,
                                    mainAxisSpacing: 18,
                                    mainAxisExtent: 220,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
          ),
        ),
      ),
    );
  }
}
