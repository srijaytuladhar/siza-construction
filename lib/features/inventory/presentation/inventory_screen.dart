import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/shared/custom_widgets.dart';
import '../../../../core/shared/glass_card.dart';
import '../../../../core/shared/models.dart';
import '../../../../core/shared/providers.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  String _selectedWarehouse = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final inventory = ref.watch(inventoryListProvider);

    // Categories and Warehouses lists
    final categories = ['all', ...inventory.map((i) => i.category).toSet().toList()];
    final warehouses = ['all', ...inventory.map((i) => i.warehouse).toSet().toList()];

    // Calculations
    final totalItems = inventory.length;
    final totalStockQty = inventory.fold(0.0, (sum, i) => sum + i.stock);
    final lowStockItems = inventory.where((i) => i.stock < i.minStock).toList();

    // Filters
    final filteredInventory = inventory.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          item.category.toLowerCase().contains(_searchController.text.toLowerCase());
      
      final matchesCat = _selectedCategory == 'all' || item.category == _selectedCategory;
      final matchesWH = _selectedWarehouse == 'all' || item.warehouse == _selectedWarehouse;

      return matchesSearch && matchesCat && matchesWH;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Logistics & Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => _openBarcodeScannerSimulator(context),
          ),
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            onPressed: () => _showAddItemDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter & Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search material ledger...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: const InputDecoration(labelText: 'Category', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                        items: categories.map((cat) {
                          return DropdownMenuItem(value: cat, child: Text(cat == 'all' ? 'All Categories' : cat, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCategory = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedWarehouse,
                        decoration: const InputDecoration(labelText: 'Warehouse', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                        items: warehouses.map((wh) {
                          return DropdownMenuItem(value: wh, child: Text(wh == 'all' ? 'All Warehouses' : wh, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedWarehouse = val);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Main list with stats
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Low Stock warnings banner
                  if (lowStockItems.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Low Stock Alerts (${lowStockItems.length})',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 13),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ...lowStockItems.map((item) => Text(
                                '• ${item.name}: only ${item.stock} ${item.unit} remaining (${item.warehouse})',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                              )),
                        ],
                      ),
                    ),
                  ],

                  // Ledger Items List
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Material Ledger ($totalItems types)', style: const TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('Total Qty: ${totalStockQty.toInt()}', style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (filteredInventory.isEmpty)
                    const EmptyStateWidget(
                      title: 'Inventory Empty',
                      message: 'Add items or check your filters.',
                      icon: Icons.inventory_2_outlined,
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredInventory.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, idx) {
                        final item = filteredInventory[idx];
                        final isLow = item.stock < item.minStock;

                        return GestureDetector(
                          onTap: () {
                            context.push('/inventory/${item.id}');
                          },
                          child: GlassCard(
                            child: Row(
                              children: [
                                // Icon
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isLow 
                                        ? Colors.orange.withOpacity(0.12) 
                                        : theme.primaryColor.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    isLow ? Icons.warning_amber_rounded : Icons.construction_rounded,
                                    color: isLow ? Colors.orange : theme.primaryColor,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                // Text details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 2),
                                      Text('${item.category} • ${item.warehouse}', style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                                    ],
                                  ),
                                ),
                                // Quantity indicator
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${item.stock} ${item.unit}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: isLow ? Colors.orange : null,
                                      ),
                                    ),
                                    Text(
                                      'Min: ${item.minStock.toInt()}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog(context) {
    final nameController = TextEditingController();
    final categoryController = TextEditingController();
    final stockController = TextEditingController();
    final minStockController = TextEditingController();
    final unitController = TextEditingController(text: 'bags');
    final warehouseController = TextEditingController(text: 'Site A Storehouse');

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Add Material Type'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Item Name')),
              const SizedBox(height: 12),
              TextField(controller: categoryController, decoration: const InputDecoration(labelText: 'Category (e.g. Masonry)')),
              const SizedBox(height: 12),
              TextField(controller: stockController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Initial Stock Qty')),
              const SizedBox(height: 12),
              TextField(controller: minStockController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min Alert Threshold')),
              const SizedBox(height: 12),
              TextField(controller: unitController, decoration: const InputDecoration(labelText: 'Stock Unit (e.g. bags, tons, pcs)')),
              const SizedBox(height: 12),
              TextField(controller: warehouseController, decoration: const InputDecoration(labelText: 'Warehouse Location')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              final qty = double.tryParse(stockController.text) ?? 0.0;
              final min = double.tryParse(minStockController.text) ?? 0.0;

              final newItem = InventoryItemModel(
                id: Uuid().v4(),
                name: nameController.text.trim(),
                category: categoryController.text.trim().isEmpty ? 'Aggregates' : categoryController.text.trim(),
                stock: qty,
                minStock: min,
                unit: unitController.text.trim(),
                warehouse: warehouseController.text.trim(),
                lastUpdated: DateTime.now().toIso8601String(),
                history: [
                  InventoryHistoryModel(
                    time: DateTime.now().toIso8601String(),
                    type: 'in',
                    quantity: qty,
                    reference: 'Initial inventory load',
                  )
                ],
              );

              ref.read(inventoryListProvider.notifier).addItem(newItem);
              Navigator.pop(c);
            },
            child: const Text('Load Item'),
          ),
        ],
      ),
    );
  }

  // --- BARCODE SCANNER SIMULATOR MOCKUP ---
  void _openBarcodeScannerSimulator(context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Color(0xff090d16),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              const Text(
                'Barcode / QR Scanner Simulator',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Scanning for construction material codes...',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 32),
              
              // Simulated Camera Feed Overlay
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40.0),
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.blueAccent.shade400, width: 2),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Crosshair lines
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.redAccent, width: 1.5),
                            ),
                          ),
                          // Pulse scan bar
                          Positioned(
                            top: 80,
                            child: Container(
                              width: 160,
                              height: 3,
                              color: Colors.redAccent,
                            ),
                          ),
                          const Icon(Icons.qr_code_2_rounded, size: 80, color: Colors.white24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              // Trigger scan simulator button
              Padding(
                padding: const EdgeInsets.all(32.0),
                child: CustomButton(
                  text: 'Simulate Code Scan',
                  onPressed: () {
                    Navigator.pop(context); // Close scanner
                    _handleScannedResult(ref);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleScannedResult(WidgetRef ref) {
    final inventory = ref.read(inventoryListProvider);
    if (inventory.isEmpty) return;

    // Pick a random item from ledger
    final randomIdx = Random().nextInt(inventory.length);
    final item = inventory[randomIdx];

    // Open a dispatch/receive dialog for the scanned item
    showDialog(
      context: context,
      builder: (c) {
        final qtyController = TextEditingController();
        return AlertDialog(
          title: Text('Scanned: ${item.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Warehouse: ${item.warehouse}'),
              Text('Current Stock: ${item.stock} ${item.unit}'),
              const SizedBox(height: 16),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Movement Quantity',
                  hintText: 'e.g. 50',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (qtyController.text.isEmpty) return;
                final qty = double.tryParse(qtyController.text) ?? 0.0;
                ref.read(inventoryListProvider.notifier).dispatchStock(item.id, qty, 'Simulated QR Scanner Dispatch');
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Dispatched $qty ${item.unit} of ${item.name}')),
                );
              },
              child: const Text('Dispatch (OUT)', style: TextStyle(color: Colors.orange)),
            ),
            TextButton(
              onPressed: () {
                if (qtyController.text.isEmpty) return;
                final qty = double.tryParse(qtyController.text) ?? 0.0;
                ref.read(inventoryListProvider.notifier).receiveStock(item.id, qty, 'Simulated QR Scanner Receive');
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Received $qty ${item.unit} of ${item.name}')),
                );
              },
              child: const Text('Receive (IN)', style: TextStyle(color: Colors.green)),
            ),
          ],
        );
      },
    );
  }
}
