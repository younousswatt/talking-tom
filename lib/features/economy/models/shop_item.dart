import 'package:material_ui/material_ui.dart';

class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.price,
    required this.unlockLevel,
    required this.icon,
  });

  final String id;
  final String name;
  final int price;
  final int unlockLevel;
  final IconData icon;
}

const shopItems = [
  ShopItem(
    id: 'collar-basic',
    name: 'Teal Collar',
    price: 0,
    unlockLevel: 1,
    icon: Icons.sports,
  ),
  ShopItem(
    id: 'hat-sun',
    name: 'Sunny Hat',
    price: 180,
    unlockLevel: 2,
    icon: Icons.wb_sunny,
  ),
  ShopItem(
    id: 'glasses-coral',
    name: 'Coral Glasses',
    price: 240,
    unlockLevel: 3,
    icon: Icons.visibility,
  ),
  ShopItem(
    id: 'hat-party',
    name: 'Party Crown',
    price: 350,
    unlockLevel: 4,
    icon: Icons.celebration,
  ),
];
