import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/shared/glass_card.dart';
import '../../../../core/shared/providers.dart';
import '../../../../core/shared/models.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(context, ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Watch states
    final user = ref.watch(authProvider);
    final projects = ref.watch(projectListProvider);
    final leads = ref.watch(leadListProvider);
    final inventory = ref.watch(inventoryListProvider);
    final finance = ref.watch(financeListProvider);

    // Calculate executive parameters
    final activeProjectsCount = projects.where((p) => p.status == 'active').length;
    final totalPipelineValue = leads.fold(0.0, (sum, item) => sum + item.value);
    final lowStockItemsCount = inventory.where((item) => item.stock < item.minStock).length;
    
    final currentMonthExpenses = finance
        .where((r) => r.type == 'expense' && r.status == 'approved')
        .fold(0.0, (sum, item) => sum + item.amount);

    final recentActivities = projects.expand((p) => p.activities.map((a) {
      return {'projName': p.name, 'activity': a};
    })).toList();
    recentActivities.sort((a, b) {
      final tA = (a['activity'] as ActivityLogModel).time;
      final tB = (b['activity'] as ActivityLogModel).time;
      return tB.compareTo(tA);
    });

    final currencyFormatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            // Simulated pull to refresh
            await Future.delayed(const Duration(milliseconds: 1000));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Executive Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? const Color(0xff94a3b8) : const Color(0xff64748b),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.name ?? 'Surya Poudel',
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          user?.role ?? 'Project Manager',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: theme.primaryColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Toggle Light/Dark Mode
                        IconButton(
                          onPressed: () {
                            ref.read(themeProvider.notifier).toggleTheme();
                          },
                          icon: Icon(
                            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Profile Circle
                        GestureDetector(
                          onTap: () => context.push('/profile'),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundImage: NetworkImage(
                              user?.avatar ?? 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 2. KPI Metrics Horizontal Scroll
                SizedBox(
                  height: 120,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildKpiCard(
                        context,
                        title: 'Active Projects',
                        value: '$activeProjectsCount Active',
                        subtitle: '${projects.length} Total Projects',
                        icon: Icons.assignment_rounded,
                        color: Colors.blue.shade400,
                      ),
                      _buildKpiCard(
                        context,
                        title: 'CRM Pipeline',
                        value: currencyFormatter.format(totalPipelineValue),
                        subtitle: 'Opportunities',
                        icon: Icons.insights_rounded,
                        color: Colors.purple.shade400,
                      ),
                      _buildKpiCard(
                        context,
                        title: 'Finance Outflow',
                        value: currencyFormatter.format(currentMonthExpenses),
                        subtitle: 'Monthly Approved',
                        icon: Icons.account_balance_wallet_rounded,
                        color: Colors.green.shade400,
                      ),
                      _buildKpiCard(
                        context,
                        title: 'Low Stock Alerts',
                        value: '$lowStockItemsCount Items',
                        subtitle: 'Reorder suggested',
                        icon: Icons.warning_amber_rounded,
                        color: Colors.orange.shade400,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Premium Graph: Cash Flow Analytics
                const Text(
                  'Financial Analytics',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildAnalyticsCard(context),

                const SizedBox(height: 24),

                // 4. Quick Actions
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 2.2,
                  children: [
                    _buildQuickActionItem(
                      context,
                      title: 'Assign Task',
                      desc: 'Add to project logs',
                      icon: Icons.add_task_rounded,
                      color: Colors.blue,
                      onTap: () {
                        if (projects.isNotEmpty) {
                          _showAddTaskDialog(context, ref, projects.first.id);
                        }
                      },
                    ),
                    _buildQuickActionItem(
                      context,
                      title: 'Nurture Lead',
                      desc: 'Create CRM client',
                      icon: Icons.person_add_rounded,
                      color: Colors.purple,
                      onTap: () => _showAddLeadDialog(context, ref),
                    ),
                    _buildQuickActionItem(
                      context,
                      title: 'Add Expense',
                      desc: 'Record project bills',
                      icon: Icons.post_add_rounded,
                      color: Colors.green,
                      onTap: () => _showAddExpenseDialog(context, ref, projects),
                    ),
                    _buildQuickActionItem(
                      context,
                      title: 'Database Reset',
                      desc: 'Re-seed mock data',
                      icon: Icons.restart_alt_rounded,
                      color: Colors.orange,
                      onTap: () async {
                        showDialog(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: const Text('Reset Database'),
                            content: const Text('This will clear your local modifications and reload the original enterprise seed data.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(c);
                                  await resetAllDatabaseData(ref);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Database reset and seeded successfully.')),
                                    );
                                  }
                                },
                                child: const Text('Reset', style: TextStyle(color: Colors.redAccent)),
                              )
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // 5. Recent Activities
                const Text(
                  'Recent Activity History',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (recentActivities.isEmpty)
                  const GlassCard(
                    child: Center(
                      child: Text('No recent logs found'),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recentActivities.length.clamp(0, 5),
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final item = recentActivities[idx];
                      final projName = item['projName'] as String;
                      final log = item['activity'] as ActivityLogModel;
                      final time = DateTime.tryParse(log.time) ?? DateTime.now();

                      return GlassCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.primaryColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.history_rounded, size: 18, color: theme.primaryColor),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    log.message,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '$projName • ${log.userName} • ${DateFormat('jm').format(time)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard(
    context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: 170,
      margin: const EdgeInsets.only(right: 14),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
                Icon(icon, size: 18, color: color),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsCard(context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GlassCard(
      height: 180,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                  if (val.toInt() >= 0 && val.toInt() < months.length) {
                    return Text(months[val.toInt()], style: const TextStyle(fontSize: 9));
                  }
                  return const Text('');
                },
                reservedSize: 22,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  if (val % 20000 == 0 && val > 0) {
                    return Text('${(val / 1000).toInt()}k', style: const TextStyle(fontSize: 8));
                  }
                  return const Text('');
                },
                reservedSize: 28,
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            // Income Line
            LineChartBarData(
              spots: const [
                FlSpot(0, 30000),
                FlSpot(1, 45000),
                FlSpot(2, 35000),
                FlSpot(3, 60000),
                FlSpot(4, 55000),
                FlSpot(5, 75000),
              ],
              isCurved: true,
              color: Colors.blueAccent,
              barWidth: 3.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.blueAccent.withOpacity(0.08),
              ),
            ),
            // Expense Line
            LineChartBarData(
              spots: const [
                FlSpot(0, 15000),
                FlSpot(1, 28000),
                FlSpot(2, 22000),
                FlSpot(3, 40000),
                FlSpot(4, 38000),
                FlSpot(5, 48000),
              ],
              isCurved: true,
              color: Colors.purpleAccent,
              barWidth: 3.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.purpleAccent.withOpacity(0.08),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionItem(
    context, {
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    desc,
                    style: TextStyle(
                      fontSize: 9,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- QUICK ACTION DIALOGS ---

  void _showAddTaskDialog(context, WidgetRef ref, String projectId) {
    final titleController = TextEditingController();
    String priority = 'medium';

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setDialogState) => AlertDialog(
          title: const Text('Create New Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'e.g. Lay brickwork floor 1',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: ['low', 'medium', 'high'].map((p) {
                  return DropdownMenuItem(value: p, child: Text(p.toUpperCase()));
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() {
                      priority = val;
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) return;
                
                final newTask = TaskModel(
                  id: Uuid().v4(),
                  title: titleController.text.trim(),
                  status: 'todo',
                  priority: priority,
                  assignedTo: 'You',
                  dueDate: DateTime.now().add(const Duration(days: 7)).toIso8601String().substring(0, 10),
                );

                ref.read(projectListProvider.notifier).addTask(projectId, newTask);
                Navigator.pop(c);
              },
              child: const Text('Create'),
            )
          ],
        ),
      ),
    );
  }

  void _showAddLeadDialog(context, WidgetRef ref) {
    final companyController = TextEditingController();
    final contactController = TextEditingController();
    final valueController = TextEditingController();

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Add CRM Lead'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: companyController, decoration: const InputDecoration(labelText: 'Company/Lead Name')),
            const SizedBox(height: 12),
            TextField(controller: contactController, decoration: const InputDecoration(labelText: 'Contact Person')),
            const SizedBox(height: 12),
            TextField(
              controller: valueController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Estimated Deal Value (Rs.)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (companyController.text.trim().isEmpty) return;
              final val = double.tryParse(valueController.text) ?? 0.0;

              final newLead = LeadModel(
                id: Uuid().v4(),
                company: companyController.text.trim(),
                value: val,
                status: 'new',
                contactName: contactController.text.isEmpty ? 'N/A' : contactController.text,
                email: 'contact@${companyController.text.toLowerCase().replaceAll(' ', '')}.com',
                phone: '+977-9851000000',
                source: 'Manual entry',
                notes: 'Lead created from Quick Actions.',
                timeline: [
                  LeadTimelineModel(
                    time: DateTime.now().toIso8601String(),
                    type: 'notification',
                    title: 'Lead created',
                    desc: 'Lead logged in offline database.',
                  )
                ],
              );

              ref.read(leadListProvider.notifier).addLead(newLead);
              Navigator.pop(c);
            },
            child: const Text('Add Lead'),
          )
        ],
      ),
    );
  }

  void _showAddExpenseDialog(context, WidgetRef ref, List<ProjectModel> projects) {
    if (projects.isEmpty) return;
    
    final descController = TextEditingController();
    final amountController = TextEditingController();
    String selectedProject = projects.first.name;
    String category = 'Materials';

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Log Project Expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedProject,
                decoration: const InputDecoration(labelText: 'Project'),
                items: projects.map((p) => DropdownMenuItem(value: p.name, child: Text(p.name, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => selectedProject = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Expense Amount (Rs.)'),
              ),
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
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                if (descController.text.trim().isEmpty) return;
                final amt = double.tryParse(amountController.text) ?? 0.0;

                final newExp = FinanceRecordModel(
                  id: Uuid().v4(),
                  type: 'expense',
                  expenseNumber: 'EXP-2026-0${ref.read(financeListProvider).length + 1}',
                  project: selectedProject,
                  party: 'Site Vendor',
                  amount: amt,
                  category: category,
                  status: 'approved', // auto approved locally
                  date: DateTime.now().toIso8601String().substring(0, 10),
                  description: descController.text.trim(),
                );

                ref.read(financeListProvider.notifier).addRecord(newExp);
                Navigator.pop(c);
              },
              child: const Text('Record'),
            )
          ],
        ),
      ),
    );
  }
}
