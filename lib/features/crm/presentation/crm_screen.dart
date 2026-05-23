import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/shared/custom_widgets.dart';
import '../../../../core/shared/glass_card.dart';
import '../../../../core/shared/models.dart';
import '../../../../core/shared/providers.dart';

class CrmScreen extends ConsumerStatefulWidget {
  const CrmScreen({super.key});

  @override
  ConsumerState<CrmScreen> createState() => _CrmScreenState();
}

class _CrmScreenState extends ConsumerState<CrmScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatusFilter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final leads = ref.watch(leadListProvider);

    // Calculations
    final totalLeads = leads.length;
    final wonLeads = leads.where((l) => l.status == 'won').length;
    final lostLeads = leads.where((l) => l.status == 'lost').length;
    final conversionRate = totalLeads == 0 
        ? 0.0 
        : (wonLeads / (totalLeads - leads.where((l) => l.status == 'new' || l.status == 'qualified').length)) * 100;
        
    final activePipelineVal = leads
        .where((l) => l.status != 'won' && l.status != 'lost')
        .fold(0.0, (sum, item) => sum + item.value);

    // Apply Search and Filters
    final filteredLeads = leads.where((l) {
      final matchesSearch = l.company.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          l.contactName.toLowerCase().contains(_searchController.text.toLowerCase());
      
      final matchesStatus = _selectedStatusFilter == 'all' || l.status == _selectedStatusFilter;
      
      return matchesSearch && matchesStatus;
    }).toList();

    final currencyFormatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRM & Lead Board'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded),
            onPressed: () => _showAddLeadDialog(context),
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
                    hintText: 'Search companies, clients...',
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'All Leads'),
                      const SizedBox(width: 8),
                      _buildFilterChip('new', 'New'),
                      const SizedBox(width: 8),
                      _buildFilterChip('qualified', 'Qualified'),
                      const SizedBox(width: 8),
                      _buildFilterChip('proposal_sent', 'Proposal'),
                      const SizedBox(width: 8),
                      _buildFilterChip('negotiation', 'Negotiation'),
                      const SizedBox(width: 8),
                      _buildFilterChip('won', 'Won'),
                      const SizedBox(width: 8),
                      _buildFilterChip('lost', 'Lost'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main list with pipeline chart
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
                              const Text('CONVERSION RATE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('${conversionRate.isNaN ? 0 : conversionRate.toInt()}%', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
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
                              const Text('ACTIVE PIPELINE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(currencyFormatter.format(activePipelineVal), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Sales Funnel Chart
                  if (leads.isNotEmpty) ...[
                    const Text('Sales Funnel Distribution', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildPipelineChart(context, leads),
                    const SizedBox(height: 24),
                  ],

                  // Leads list header
                  Text('Opportunity Leads (${filteredLeads.length})', style: const TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  if (filteredLeads.isEmpty)
                    const EmptyStateWidget(
                      title: 'No Leads Logged',
                      message: 'No lead matched your current filter criteria.',
                      icon: Icons.group_off_outlined,
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredLeads.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, idx) {
                        final lead = filteredLeads[idx];
                        return GestureDetector(
                          onTap: () {
                            context.push('/crm/${lead.id}');
                          },
                          child: GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        lead.company,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    _buildStatusBadge(lead.status),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Contact: ${lead.contactName}',
                                      style: TextStyle(fontSize: 12, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                                    ),
                                    Text(
                                      currencyFormatter.format(lead.value),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: lead.status == 'won' ? Colors.green : (lead.status == 'lost' ? Colors.redAccent : null),
                                      ),
                                    ),
                                  ],
                                ),
                                if (lead.nextFollowUp != null) ...[
                                  const SizedBox(height: 10),
                                  const Divider(height: 1),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Icon(Icons.alarm_on_rounded, size: 12, color: Colors.blueAccent),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Next Call: ${DateFormat('MMM d, jm').format(DateTime.parse(lead.nextFollowUp!))}',
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.blueAccent),
                                      ),
                                    ],
                                  ),
                                ]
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

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _selectedStatusFilter == value;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedStatusFilter = value;
          });
        }
      },
      selectedColor: theme.primaryColor.withOpacity(0.15),
      checkmarkColor: theme.primaryColor,
      backgroundColor: isDark ? const Color(0xff121826) : Colors.white,
      labelStyle: TextStyle(
        color: isSelected 
            ? theme.primaryColor 
            : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'new':
        color = Colors.blue;
        break;
      case 'qualified':
        color = Colors.indigo;
        break;
      case 'proposal_sent':
        color = Colors.orange;
        break;
      case 'negotiation':
        color = Colors.purple;
        break;
      case 'won':
        color = Colors.green;
        break;
      case 'lost':
      default:
        color = Colors.redAccent;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildPipelineChart(context, List<LeadModel> leads) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Tally stages
    final newCount = leads.where((l) => l.status == 'new').length;
    final qualCount = leads.where((l) => l.status == 'qualified').length;
    final propCount = leads.where((l) => l.status == 'proposal_sent').length;
    final negCount = leads.where((l) => l.status == 'negotiation').length;
    final wonCount = leads.where((l) => l.status == 'won').length;
    final lostCount = leads.where((l) => l.status == 'lost').length;

    final total = leads.length;

    return GlassCard(
      height: 180,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 36,
                sections: [
                  if (newCount > 0) PieChartSectionData(value: newCount.toDouble(), color: Colors.blue, radius: 12, showTitle: false),
                  if (qualCount > 0) PieChartSectionData(value: qualCount.toDouble(), color: Colors.indigo, radius: 12, showTitle: false),
                  if (propCount > 0) PieChartSectionData(value: propCount.toDouble(), color: Colors.orange, radius: 12, showTitle: false),
                  if (negCount > 0) PieChartSectionData(value: negCount.toDouble(), color: Colors.purple, radius: 12, showTitle: false),
                  if (wonCount > 0) PieChartSectionData(value: wonCount.toDouble(), color: Colors.green, radius: 12, showTitle: false),
                  if (lostCount > 0) PieChartSectionData(value: lostCount.toDouble(), color: Colors.redAccent, radius: 12, showTitle: false),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegendItem('New', Colors.blue, newCount, total),
                _buildLegendItem('Qualified', Colors.indigo, qualCount, total),
                _buildLegendItem('Proposal', Colors.orange, propCount, total),
                _buildLegendItem('Negotiate', Colors.purple, negCount, total),
                _buildLegendItem('Won', Colors.green, wonCount, total),
                _buildLegendItem('Lost', Colors.redAccent, lostCount, total),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, int count, int total) {
    if (count == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          const Spacer(),
          Text('${((count/total)*100).toInt()}%', style: TextStyle(fontSize: 10, color: Colors.grey.shade400)),
        ],
      ),
    );
  }

  void _showAddLeadDialog(context) {
    final companyController = TextEditingController();
    final contactController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final valueController = TextEditingController();

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Add Lead Prospect'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: companyController, decoration: const InputDecoration(labelText: 'Company/Project Name')),
              const SizedBox(height: 12),
              TextField(controller: contactController, decoration: const InputDecoration(labelText: 'Client Contact Name')),
              const SizedBox(height: 12),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone')),
              const SizedBox(height: 12),
              TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email Address')),
              const SizedBox(height: 12),
              TextField(
                controller: valueController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Deal Estimation Value (Rs.)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (companyController.text.trim().isEmpty) return;
              final val = double.tryParse(valueController.text) ?? 0.0;

              final newL = LeadModel(
                id: Uuid().v4(),
                company: companyController.text.trim(),
                value: val,
                status: 'new',
                contactName: contactController.text.trim().isEmpty ? 'N/A' : contactController.text.trim(),
                email: emailController.text.trim().isEmpty ? 'N/A' : emailController.text.trim(),
                phone: phoneController.text.trim().isEmpty ? 'N/A' : phoneController.text.trim(),
                source: 'Manual entry',
                notes: 'Lead logged in CRM.',
                timeline: [
                  LeadTimelineModel(
                    time: DateTime.now().toIso8601String(),
                    type: 'notification',
                    title: 'Lead Registered',
                    desc: 'Logged to local CRM cache database.',
                  )
                ],
              );

              ref.read(leadListProvider.notifier).addLead(newL);
              Navigator.pop(c);
            },
            child: const Text('Register'),
          ),
        ],
      ),
    );
  }
}
