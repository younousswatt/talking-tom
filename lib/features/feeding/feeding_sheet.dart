import 'package:material_ui/material_ui.dart';

class FeedingItem {
  const FeedingItem({
    required this.name,
    required this.icon,
    required this.hunger,
    required this.happiness,
  });

  final String name;
  final IconData icon;
  final double hunger;
  final double happiness;
}

const feedingItems = [
  FeedingItem(
    name: 'Berry Cup',
    icon: Icons.local_cafe,
    hunger: 18,
    happiness: 3,
  ),
  FeedingItem(
    name: 'Fish Sandwich',
    icon: Icons.set_meal,
    hunger: 28,
    happiness: 5,
  ),
  FeedingItem(
    name: 'Rainbow Bowl',
    icon: Icons.rice_bowl,
    hunger: 22,
    happiness: 8,
  ),
];

Future<FeedingItem?> showFeedingSheet(BuildContext context) {
  return showModalBottomSheet<FeedingItem>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const FeedingSheet(),
  );
}

class FeedingSheet extends StatelessWidget {
  const FeedingSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Drag food to Pip',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            DragTarget<FeedingItem>(
              onWillAcceptWithDetails: (_) => true,
              onAcceptWithDetails: (details) =>
                  Navigator.of(context).pop(details.data),
              builder: (context, candidates, rejected) {
                return Container(
                  width: double.infinity,
                  height: 150,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: candidates.isNotEmpty
                        ? const Color(0x332EAA7E)
                        : const Color(0xFFF5E7D2),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF4DB6AC),
                      width: 2,
                    ),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.pets, size: 52),
                      SizedBox(height: 8),
                      Text('Drop here'),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (final item in feedingItems)
                  Draggable<FeedingItem>(
                    data: item,
                    feedback: _FoodCard(item: item, dragging: true),
                    childWhenDragging: Opacity(
                      opacity: 0.35,
                      child: _FoodCard(item: item),
                    ),
                    child: _FoodCard(item: item),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FoodCard extends StatelessWidget {
  const _FoodCard({required this.item, this.dragging = false});

  final FeedingItem item;
  final bool dragging;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: dragging ? 8 : 1,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 100,
        height: 82,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: const Color(0xFFFF8066)),
            const SizedBox(height: 6),
            Text(
              item.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
