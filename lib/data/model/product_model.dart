/// Modelo de produto com preço armazenado exclusivamente em centavos inteiros (RF05–RF07).
class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.category,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int priceCents;
  final String category;
  final bool isActive;
  final DateTime createdAt;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      priceCents: (json['price_cents'] as num?)?.toInt() ?? 0,
      category: json['category']?.toString() ?? 'Geral',
      isActive: (json['is_active'] as num?) == 1 || json['is_active'] == true,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'price_cents': priceCents,
      'category': category,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    int? priceCents,
    String? category,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      priceCents: priceCents ?? this.priceCents,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
