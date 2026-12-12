import 'product.dart';

class Category {
  const Category._(this.id, this.name);

  final String id;
  final String name;

  factory Category.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! String ||
        !Product.isValidId(id) ||
        name is! String ||
        name.trim().isEmpty) {
      throw const FormatException('Geçersiz kategori.');
    }
    return Category._(id, name.trim());
  }
}
