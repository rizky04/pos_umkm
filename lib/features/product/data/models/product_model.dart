import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  final int? id;
  final int? categoryId;
  final String name;
  final double purchasePrice;
  final double sellingPrice;
  final int stock;
  final String? barcode;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProductModel({
    this.id,
    this.categoryId,
    required this.name,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.stock,
    this.barcode,
    required this.createdAt,
    required this.updatedAt,
  });

  ProductModel copyWith({
    int? id,
    int? categoryId,
    String? name,
    double? purchasePrice,
    double? sellingPrice,
    int? stock,
    String? barcode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      stock: stock ?? this.stock,
      barcode: barcode ?? this.barcode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'stock': stock,
      'barcode': barcode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'],
      categoryId: map['category_id'],
      name: map['name'] ?? '',
      purchasePrice: (map['purchase_price'] ?? 0).toDouble(),
      sellingPrice: (map['selling_price'] ?? 0).toDouble(),
      stock: map['stock'] ?? 0,
      barcode: map['barcode'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  @override
  List<Object?> get props => [
        id,
        categoryId,
        name,
        purchasePrice,
        sellingPrice,
        stock,
        barcode,
        createdAt,
        updatedAt,
      ];
}
