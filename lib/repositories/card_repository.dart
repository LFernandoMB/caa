import '../models/communication_card_model.dart';
import '../services/database_service.dart';

class CardRepository {
  const CardRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<List<CommunicationCardModel>> getByCategory(int categoryId) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'cards',
      where: 'category_id = ?',
      whereArgs: [categoryId],
      orderBy: 'sort_order ASC, id ASC',
    );

    return result.map(CommunicationCardModel.fromMap).toList();
  }

  Future<CommunicationCardModel> insert(CommunicationCardModel card) async {
    final db = await _databaseService.database;
    final id = await db.insert('cards', card.toMap());

    return card.copyWith(id: id);
  }

  Future<void> update(CommunicationCardModel card) async {
    final db = await _databaseService.database;
    await db.update(
      'cards',
      card.toMap(),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<void> delete(int cardId) async {
    final db = await _databaseService.database;
    await db.delete(
      'cards',
      where: 'id = ?',
      whereArgs: [cardId],
    );
  }
}
