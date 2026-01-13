import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item_model.dart';
import '../services/firebase_service.dart';

class MenuItemRepository {
  final CollectionReference _menu =
      FirebaseService.menuItems;

  // 1️⃣ Thêm menu item (3đ)
  Future<void> addMenuItem(MenuItemModel item) async {
    await _menu.doc(item.id).set({
      'name': item.name,
      'description': item.description,
      'category': item.category,
      'price': item.price,
      'imageUrl': item.imageUrl,
      'ingredients': item.ingredients,
      'isVegetarian': item.isVegetarian,
      'isSpicy': item.isSpicy,
      'isAvailable': item.isAvailable,
      'rating': item.rating,
      'preparationTime': item.preparationTime,
      'createdAt': item.createdAt,
    });
  }

  // 2️⃣ Lấy theo ID (2đ)
  Future<MenuItemModel?> getMenuItemById(String id) async {
    final doc = await _menu.doc(id).get();
    if (!doc.exists) return null;
    return MenuItemModel.fromMap(
        doc.id, doc.data() as Map<String, dynamic>);
  }

  // 3️⃣ Lấy tất cả (2đ)
  Stream<List<MenuItemModel>> getAllMenuItems() {
    return _menu.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuItemModel.fromMap(
              doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // 4️⃣ Tìm kiếm (4đ)
  Future<List<MenuItemModel>> searchMenuItems(String keyword) async {
    final snapshot = await _menu.get();

    return snapshot.docs
        .where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = data['name'].toString().toLowerCase();
          final desc = data['description'].toString().toLowerCase();
          final ingredients =
              List<String>.from(data['ingredients'] ?? [])
                  .join(',')
                  .toLowerCase();

          return name.contains(keyword.toLowerCase()) ||
              desc.contains(keyword.toLowerCase()) ||
              ingredients.contains(keyword.toLowerCase());
        })
        .map((doc) =>
            MenuItemModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }

  // 5️⃣ Lọc (3đ)
  Future<List<MenuItemModel>> filterMenuItems({
    String? category,
    bool? isVegetarian,
    bool? isSpicy,
  }) async {
    Query query = _menu;

    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    if (isVegetarian != null) {
      query = query.where('isVegetarian', isEqualTo: isVegetarian);
    }
    if (isSpicy != null) {
      query = query.where('isSpicy', isEqualTo: isSpicy);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => MenuItemModel.fromMap(
            doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }
}
