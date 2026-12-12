class Product {
  Product._({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.priceKurus,
    required this.stock,
    required this.description,
    required this.imageAsset,
    required this.featured,
    required Map<String, String> specifications,
  }) : specifications = Map.unmodifiable(specifications);

  final String id;
  final String name;
  final String categoryId;
  final String categoryName;
  final int priceKurus;
  final int stock;
  final String description;
  final String imageAsset;
  final bool featured;
  final Map<String, String> specifications;

  static final _idPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
  static final _assetPattern = RegExp(
    r'^assets/images/[a-z0-9_-]+\.(png|webp|jpg)$',
  );

  static bool isValidId(String id) => _idPattern.hasMatch(id);

  factory Product.fromJson(Map<String, Object?> json) {
    final id = _readText(json, 'id');
    final categoryId = _readText(json, 'categoryId');
    final imageAsset = _readText(json, 'imageAsset');
    if (!isValidId(id) || !isValidId(categoryId)) {
      throw const FormatException('Geçersiz ürün veya kategori kimliği.');
    }
    if (!_assetPattern.hasMatch(imageAsset)) {
      throw const FormatException('Geçersiz ürün görseli yolu.');
    }

    final featured = json['featured'];
    if (featured is! bool) throw const FormatException('Geçersiz featured.');
    final specs = <String, String>{};
    if (json.containsKey('specifications')) {
      final value = json['specifications'];
      if (value is! Map<String, Object?>) {
        throw const FormatException('Geçersiz ürün özellikleri.');
      }
      for (final key in value.keys) {
        if (key.trim().isEmpty) throw const FormatException('Boş özellik adı.');
        specs[key] = _readText(value, key);
      }
    }
    return Product._(
      id: id,
      name: _readText(json, 'name'),
      categoryId: categoryId,
      categoryName: _readText(json, 'categoryName'),
      priceKurus: _readNonNegativeInt(json, 'priceKurus'),
      stock: _readNonNegativeInt(json, 'stock'),
      description: _readText(json, 'description'),
      imageAsset: imageAsset,
      featured: featured,
      specifications: specs,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'categoryId': categoryId,
    'categoryName': categoryName,
    'priceKurus': priceKurus,
    'stock': stock,
    'description': description,
    'imageAsset': imageAsset,
    'featured': featured,
    if (specifications.isNotEmpty) 'specifications': specifications,
  };

  static String _readText(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Geçersiz veya eksik alan: $key.');
    }
    return value.trim();
  }

  static int _readNonNegativeInt(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! int || value < 0)
      throw FormatException('Geçersiz sayı: $key.');
    return value;
  }
}
