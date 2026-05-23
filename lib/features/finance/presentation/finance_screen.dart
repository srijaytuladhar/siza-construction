import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/shared/custom_widgets.dart';
import '../../../../core/shared/glass_card.dart';
import '../../../../core/shared/models.dart';
import '../../../../core/shared/providers.dart';

class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}



class _FinanceScreenState extends ConsumerState<FinanceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final financeRecords = ref.watch(financeListProvider);

    // Filter search
    final filteredRecords = financeRecords.where((r) {
      final matchesSearch = r.project.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          r.party.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          r.category.toLowerCase().contains(_searchController.text.toLowerCase());
      return matchesSearch;
    }).toList();

    final invoices = filteredRecords.where((r) => r.type == 'invoice').toList();
    final expenses = filteredRecords.where((r) => r.type == 'expense').toList();

    // Calculations
    final totalIncome = financeRecords
        .where((r) => r.type == 'invoice' && r.status == 'paid')
        .fold(0.0, (sum, r) => sum + r.amount);

    final totalExpense = financeRecords
        .where((r) => r.type == 'expense' && r.status == 'approved')
        .fold(0.0, (sum, r) => sum + r.amount);

    final netCashFlow = totalIncome - totalExpense;
    final pendingInvoicesCount = financeRecords.where((r) => r.type == 'invoice' && r.status == 'pending').length;

    final currencyFormatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finance Ledger'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_chart_rounded),
            onPressed: () => _showAddRecordDialog(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.primaryColor,
          unselectedLabelColor: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          indicatorColor: theme.primaryColor,
          tabs: const [
            Tab(text: 'Invoices Billing'),
            Tab(text: 'Expense Journals'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Filter Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search project ledger, vendors...',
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
          ),

          // Overview KPI block + Charts
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KPI Overview Cards
                  Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('NET CASH FLOW', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(
                                currencyFormatter.format(netCashFlow),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: netCashFlow >= 0 ? Colors.green : Colors.redAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('PENDING BILLS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(
                                '$pendingInvoicesCount Invoices',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: pendingInvoicesCount > 0 ? Colors.orange : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Cash Flow Bar Chart
                  const Text('Monthly Cash flow trends', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildMonthlyCashflowChart(context, totalIncome, totalExpense),
                  const SizedBox(height: 24),

                  // Ledger tabs list
                  SizedBox(
                    height: 500, // fixed container for lists inside scrollview
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildInvoiceList(context, ref, invoices, currencyFormatter),
                        _buildExpenseList(context, ref, expenses, currencyFormatter),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyCashflowChart(context, double income, double expense) {
    return GlassCard(
      height: 200,
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  const label = ['Budget', 'Actual'];
                  if (val.toInt() >= 0 && val.toInt() < label.length) {
                    return Text(label[val.toInt()], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold));
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(toY: income, color: Colors.blueAccent, width: 18, borderRadius: BorderRadius.circular(6)),
                BarChartRodData(toY: expense, color: Colors.purpleAccent, width: 18, borderRadius: BorderRadius.circular(6)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceList(context, WidgetRef ref, List<FinanceRecordModel> items, NumberFormat currencyFormatter) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (items.isEmpty) {
      return const EmptyStateWidget(title: 'No Invoices', message: 'Create billing invoices to track client payouts.', icon: Icons.receipt_outlined);
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final invoice = items[idx];
        final isPaid = invoice.status == 'paid';

        return GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(invoice.invoiceNumber ?? 'INV-000', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  _buildStatusBadge(invoice.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(invoice.project, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              Text('Client: ${invoice.party} • Category: ${invoice.category}', style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(currencyFormatter.format(invoice.amount), style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isPaid ? Colors.green : Colors.blueAccent)),
                  if (invoice.status == 'pending') ...[
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        minimumSize: const Size(60, 28),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        ref.read(financeListProvider.notifier).approveRecord(invoice.id);
                      },
                      child: const Text('Approve (PAY)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExpenseList(context, WidgetRef ref, List<FinanceRecordModel> items, NumberFormat currencyFormatter) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (items.isEmpty) {
      return const EmptyStateWidget(title: 'No Expenses logged', message: 'Record vendor expenses or labor vouchers.', icon: Icons.payments_outlined);
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final expense = items[idx];
        final isApproved = expense.status == 'approved';

        return GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(expense.expenseNumber ?? 'EXP-000', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  _buildStatusBadge(expense.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(expense.project, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              Text('Vendor: ${expense.party} • Category: ${expense.category}', style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(currencyFormatter.format(expense.amount), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.purpleAccent)),
                  if (expense.status == 'pending') ...[
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        minimumSize: const Size(60, 28),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        ref.read(financeListProvider.notifier).approveRecord(expense.id);
                      },
                      child: const Text('Approve bill', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'paid':
      case 'approved':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'draft':
      default:
        color = Colors.grey;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _showAddRecordDialog(context) {
    final projects = ref.read(projectListProvider);
    if (projects.isEmpty) return;

    final partyController = TextEditingController();
    final amountController = TextEditingController();
    final descController = TextEditingController();

    String selectedProject = projects.first.name;
    String type = 'invoice'; // invoice, expense
    String category = 'Consultancy';

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create Transaction Record'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Invoice (IN)')),
                        selected: type == 'invoice',
                        onSelected: (val) {
                          if (val) setDialogState(() => type = 'invoice');
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Expense (OUT)')),
                        selected: type == 'expense',
                        onSelected: (val) {
                          if (val) setDialogState(() => type = 'expense');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedProject,
                  decoration: const InputDecoration(labelText: 'Project'),
                  items: projects.map((p) => DropdownMenuItem(value: p.name, child: Text(p.name, overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedProject = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(controller: partyController, decoration: InputDecoration(labelText: type == 'invoice' ? 'Client' : 'Vendor')),
                const SizedBox(height: 12),
                TextField(controller: amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Transaction Amount (Rs.)')),
                const SizedBox(height: 12),
                TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: ['Materials', 'Labor', 'Equipment', 'Consultancy'].map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => category = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                if (partyController.text.isEmpty || amountController.text.isEmpty) return;
                final amt = double.tryParse(amountController.text) ?? 0.0;

                final newRecord = FinanceRecordModel(
                  id: Uuid().v4(),
                  type: type,
                  invoiceNumber: type == 'invoice' ? 'INV-2026-0${ref.read(financeListProvider).length + 1}' : null,
                  expenseNumber: type == 'expense' ? 'EXP-2026-0${ref.read(financeListProvider).length + 1}' : null,
                  project: selectedProject,
                  party: partyController.text.trim(),
                  amount: amt,
                  category: category,
                  status: 'pending', // all user manual entry starts as pending approval
                  date: DateTime.now().toIso8601String().substring(0, 10),
                  dueDate: DateTime.now().add(const Duration(days: 30)).toIso8601String().substring(0, 10),
                  description: descController.text.trim(),
                );

                ref.read(financeListProvider.notifier).addRecord(newRecord);
                Navigator.pop(c);
              },
              child: const Text('Log Ledger'),
            ),
          ],
        ),
      ),
    );
  }
}
