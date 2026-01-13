import 'package:flutter/material.dart';
import '../../models/menu_item_model.dart';

class MenuDetailScreen extends StatelessWidget {
  final MenuItemModel item;

  const MenuDetailScreen({required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.description),
            const SizedBox(height: 10),
            Text('Ingredients: ${item.ingredients.join(", ")}'),
            const SizedBox(height: 20),
            if (item.isAvailable)
              ElevatedButton(
                onPressed: () {},
                child: const Text('Thêm vào đơn'),
              ),
          ],
        ),
      ),
    );
  }
}
