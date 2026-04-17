class CategoryModel {
  const CategoryModel({
    this.id,
    required this.name,
    required this.colorValue,
    this.imagePath,
  });

  final int? id;
  final String name;
  final int colorValue;
  final String? imagePath;

  CategoryModel copyWith({
    int? id,
    String? name,
    int? colorValue,
    String? imagePath,
    bool clearImagePath = false,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      imagePath: clearImagePath ? null : imagePath ?? this.imagePath,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'color_value': colorValue,
      'image_path': imagePath,
    };
  }

  factory CategoryModel.fromMap(Map<String, Object?> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      colorValue: map['color_value'] as int,
      imagePath: map['image_path'] as String?,
    );
  }
}
