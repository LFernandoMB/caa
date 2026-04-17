class CommunicationCardModel {
  const CommunicationCardModel({
    this.id,
    required this.categoryId,
    required this.text,
    this.imagePath,
    required this.sortOrder,
  });

  final int? id;
  final int categoryId;
  final String text;
  final String? imagePath;
  final int sortOrder;

  CommunicationCardModel copyWith({
    int? id,
    int? categoryId,
    String? text,
    String? imagePath,
    int? sortOrder,
    bool clearImagePath = false,
  }) {
    return CommunicationCardModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      text: text ?? this.text,
      imagePath: clearImagePath ? null : imagePath ?? this.imagePath,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'text': text,
      'image_path': imagePath,
      'sort_order': sortOrder,
    };
  }

  factory CommunicationCardModel.fromMap(Map<String, Object?> map) {
    return CommunicationCardModel(
      id: map['id'] as int?,
      categoryId: map['category_id'] as int,
      text: map['text'] as String,
      imagePath: map['image_path'] as String?,
      sortOrder: map['sort_order'] as int? ?? 0,
    );
  }
}
