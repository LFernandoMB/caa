import 'package:flutter/foundation.dart';

import '../models/communication_card_model.dart';
import '../repositories/card_repository.dart';

class CardProvider extends ChangeNotifier {
  CardProvider({required CardRepository repository}) : _repository = repository;

  final CardRepository _repository;

  final Map<int, List<CommunicationCardModel>> _cardsByCategory = {};
  final Map<int, int?> _selectedCardIds = {};
  final Set<int> _loadingCategoryIds = {};

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  bool isCategoryLoading(int categoryId) {
    return _loadingCategoryIds.contains(categoryId);
  }

  List<CommunicationCardModel> cardsForCategory(int categoryId) {
    return List.unmodifiable(
      _cardsByCategory[categoryId] ?? const <CommunicationCardModel>[],
    );
  }

  int? selectedCardIdForCategory(int categoryId) {
    return _selectedCardIds[categoryId];
  }

  CommunicationCardModel? selectedCardForCategory(int categoryId) {
    final selectedId = _selectedCardIds[categoryId];
    if (selectedId == null) {
      return null;
    }

    for (final card
        in _cardsByCategory[categoryId] ?? const <CommunicationCardModel>[]) {
      if (card.id == selectedId) {
        return card;
      }
    }

    return null;
  }

  Future<void> loadCardsForCategory(
    int categoryId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cardsByCategory.containsKey(categoryId)) {
      return;
    }

    _loadingCategoryIds.add(categoryId);
    notifyListeners();

    try {
      _cardsByCategory[categoryId] = await _repository.getByCategory(categoryId);
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Nao foi possivel carregar os cartoes.';
    } finally {
      _loadingCategoryIds.remove(categoryId);
      notifyListeners();
    }
  }

  Future<CommunicationCardModel?> addCard({
    required int categoryId,
    required String text,
    String? imagePath,
  }) async {
    try {
      final currentCards =
          _cardsByCategory[categoryId] ?? const <CommunicationCardModel>[];
      final created = await _repository.insert(
        CommunicationCardModel(
          categoryId: categoryId,
          text: text,
          imagePath: imagePath,
          sortOrder: currentCards.length,
        ),
      );

      final updatedCards = [...currentCards, created]
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      _cardsByCategory[categoryId] = updatedCards;
      _errorMessage = null;
      notifyListeners();

      return created;
    } catch (error) {
      _errorMessage = 'Nao foi possivel criar o cartao.';
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateCard(CommunicationCardModel card) async {
    try {
      await _repository.update(card);
      final currentCards = <CommunicationCardModel>[
        ...(_cardsByCategory[card.categoryId] ??
            const <CommunicationCardModel>[]),
      ];
      final index = currentCards.indexWhere((item) => item.id == card.id);

      if (index != -1) {
        currentCards[index] = card;
        currentCards.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        _cardsByCategory[card.categoryId] = currentCards;
      }

      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = 'Nao foi possivel atualizar o cartao.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCard(CommunicationCardModel card) async {
    try {
      await _repository.delete(card.id!);
      final currentCards = <CommunicationCardModel>[
        ...(_cardsByCategory[card.categoryId] ??
            const <CommunicationCardModel>[]),
      ]..removeWhere((item) => item.id == card.id);

      _cardsByCategory[card.categoryId] = currentCards;

      if (_selectedCardIds[card.categoryId] == card.id) {
        _selectedCardIds[card.categoryId] = null;
      }

      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = 'Nao foi possivel excluir o cartao.';
      notifyListeners();
      return false;
    }
  }

  void selectCard({
    required int categoryId,
    required int cardId,
  }) {
    _selectedCardIds[categoryId] = cardId;
    notifyListeners();
  }

  void clearSelection(int categoryId) {
    _selectedCardIds[categoryId] = null;
    notifyListeners();
  }
}
