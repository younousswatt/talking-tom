import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/shop_item.dart';
import 'providers/economy_provider.dart';

class ShopPage extends ConsumerWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final economyState = ref.watch(economyProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pip Shop')),
      body: economyState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('The shop could not load')),
        data: (economy) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.card_giftcard),
                title: const Text('Daily reward'),
                subtitle: Text('Streak: ${economy.dailyStreak} days'),
                trailing: FilledButton(
                  onPressed: () async {
                    final claimed =
                        await ref.read(economyProvider.notifier).claimDaily();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          claimed
                              ? 'Daily reward claimed!'
                              : 'Today\'s reward was already claimed.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Claim'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final item in shopItems)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(item.icon),
                  ),
                  title: Text(item.name),
                  subtitle: Text(
                    economy.ownedItemIds.contains(item.id)
                        ? 'Owned'
                        : 'Level ${item.unlockLevel} · ${item.price} coins',
                  ),
                  trailing: FilledButton(
                    onPressed: economy.ownedItemIds.contains(item.id)
                        ? economy.equippedItemId == item.id
                            ? null
                            : () async {
                                await ref
                                    .read(economyProvider.notifier)
                                    .equip(item.id);
                              }
                        : economy.level < item.unlockLevel ||
                                economy.coins < item.price
                            ? null
                            : () async {
                                final purchased = await ref
                                    .read(economyProvider.notifier)
                                    .purchase(
                                      item.id,
                                      item.price,
                                      item.unlockLevel,
                                    );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      purchased
                                          ? '${item.name} equipped!'
                                          : 'Purchase unavailable.',
                                    ),
                                  ),
                                );
                              },
                    child: Text(
                      economy.ownedItemIds.contains(item.id)
                          ? economy.equippedItemId == item.id
                              ? 'Equipped'
                              : 'Equip'
                          : 'Buy',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
