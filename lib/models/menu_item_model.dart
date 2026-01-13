import 'package:cloud_firestore/cloud_firestore.dart';

class MenuItemModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final String imageUrl;
  final List<String> ingredients;
  final bool isVegetarian;
  final bool isSpicy;
  final bool isAvailable;
  final double rating;
  final int preparationTime;
  final Timestamp createdAt;

  MenuItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.ingredients,
    required this.isVegetarian,
    required this.isSpicy,
    required this.isAvailable,
    required this.rating,
    required this.preparationTime,
    required this.createdAt,
  });

  factory MenuItemModel.fromMap(String id, Map<String, dynamic> data) {
    return MenuItemModel(
      id: id,
      name: data['name'],
      description: data['description'],
      category: data['category'],
      price: (data['price'] as num).toDouble(),
      imageUrl: data['imageUrl'],
      ingredients: List<String>.from(data['ingredients'] ?? []),
      isVegetarian: data['isVegetarian'] ?? false,
      isSpicy: data['isSpicy'] ?? false,
      isAvailable: data['isAvailable'] ?? true,
      rating: (data['rating'] as num).toDouble(),
      preparationTime: data['preparationTime'],
      createdAt: data['createdAt'],
    );
  }
}
