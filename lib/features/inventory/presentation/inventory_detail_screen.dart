import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/shared/custom_widgets.dart';
import '../../../../core/shared/glass_card.dart';
import '../../../../core/shared/models.dart';
import '../../../../core/shared/providers.dart';

class InventoryDetailScreen extends ConsumerWidget {
  final String itemId;

  const InventoryDetailScreen({
    super.key,
    required this.itemId,
  });

  @override
  Widget build(context, ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final inventory = ref.watch(inventoryListProvider);

    // Find item
    final item = inventory.firstWhere(
      (i) => i.id == itemId,
      orElse: () => const InventoryItemModel(
        id: '',
        name: 'Item Not Found',
        category: '',
        stock: 0,
        minStock: 0,
        unit: '',
        warehouse: '',
        lastUpdated: '',
        history: [],
      ),
    );

    if (item.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Material item not found in local workspace.', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => context.pop(), child: const Text('Back')),
            ],
          ),
        ),
      );
    }

    final isLow = item.stock < item.minStock;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(item.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            onPressed: () {
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Delete Material'),
                  content: Text('Are you sure you want to permanently delete "${item.name}" from the ledger?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () {
                        ref.read(inventoryListProvider.notifier).deleteItem(item.id);
                        Navigator.pop(c);
                        context.pop();
                      },
                      child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current quantity card
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),
                  Text(
                    'CURRENT AVAILABLE STOCK',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${item.stock} ${item.unit}',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: isLow ? Colors.orange : theme.primaryColor,
                    ),
                  ),
                  if (isLow) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'Below Alert Threshold (${item.minStock.toInt()} ${item.unit})',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMetaStat('Category', item.category),
                      _buildMetaStat('Location', item.warehouse),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Dispatches and receipts actions
            const Text('Material Action Desk', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Issue (OUT)',
                    isPrimary: false,
                    icon: Icons.unarchive_outlined,
                    onPressed: () => _showMovementDialog(context, ref, item, 'out'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'Receive (IN)',
                    isPrimary: true,
                    icon: Icons.archive_outlined,
                    onPressed: () => _showMovementDialog(context, ref, item, 'in'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Log history
            const Text('Audit Movement History', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (item.history.isEmpty)
              const GlassCard(child: Center(child: Text('No movements logged.')))
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: item.history.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final log = item.history[idx];
                  final time = DateTime.tryParse(log.time) ?? DateTime.now();
                  final isDispatch = log.type == 'out';

                  return GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDispatch 
                                ? Colors.orange.withOpacity(0.12) 
                                : Colors.green.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isDispatch ? Icons.arrow_outward_rounded : Icons.south_west_rounded,
                            color: isDispatch ? Colors.orange : Colors.green,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(log.reference, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              Text(
                                DateFormat('MMM d, yyyy - j:mm a').format(time),
                                style: TextStyle(fontSize: 10, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${isDispatch ? '-' : '+'}${log.quantity} ${item.unit}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDispatch ? Colors.orange : Colors.green,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showMovementDialog(context, WidgetRef ref, InventoryItemModel item, String type) {
    final qtyController = TextEditingController();
    final refController = TextEditingController();
    final isDispatch = type == 'out';

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(isDispatch ? 'Dispatch Stock OUT' : 'Receive Stock IN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity (${item.unit})',
                hintText: 'e.g. 10',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: refController,
              decoration: const InputDecoration(
                labelText: 'Log Reference Title',
                hintText: 'e.g. Blocklaying Sector B',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (qtyController.text.isEmpty) return;
              final qty = double.tryParse(qtyController.text) ?? 0.0;
              final refMsg = refController.text.trim().isEmpty 
                  ? (isDispatch ? 'Site dispatch log' : 'Procurement load log')
                  : refController.text.trim();

              if (isDispatch) {
                ref.read(inventoryListProvider.notifier).dispatchStock(item.id, qty, refMsg);
              } else {
                ref.read(inventoryListProvider.notifier).receiveStock(item.id, qty, refMsg);
              }
              Navigator.pop(c);
            },
            child: Text(isDispatch ? 'Issue' : 'Receive'),
          ),
        ],
      ),
    );
  }
}
