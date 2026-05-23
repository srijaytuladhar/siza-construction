import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/shared/custom_widgets.dart';
import '../../../../core/shared/glass_card.dart';
import '../../../../core/shared/models.dart';
import '../../../../core/shared/providers.dart';

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all'; // all, active, completed, planning

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final projects = ref.watch(projectListProvider);

    // Apply search and filter
    final filteredProjects = projects.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          p.description.toLowerCase().contains(_searchController.text.toLowerCase());
      
      final matchesStatus = _selectedFilter == 'all' || p.status == _selectedFilter;
      
      return matchesSearch && matchesStatus;
    }).toList();

    final currencyFormatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Construction Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, size: 24),
            onPressed: () => _showAddProjectDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filters panel
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search projects, locations...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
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
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'All Projects'),
                      const SizedBox(width: 8),
                      _buildFilterChip('active', 'Active'),
                      const SizedBox(width: 8),
                      _buildFilterChip('planning', 'Planning'),
                      const SizedBox(width: 8),
                      _buildFilterChip('completed', 'Completed'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Project List view
          Expanded(
            child: filteredProjects.isEmpty
                ? const EmptyStateWidget(
                    title: 'No Projects Found',
                    message: 'Create a new project or try adjusting your search terms.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                    itemCount: filteredProjects.length,
                    itemBuilder: (context, index) {
                      final project = filteredProjects[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: GestureDetector(
                          onTap: () {
                            context.push('/project/${project.id}');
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
                                        project.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    _buildStatusBadge(project.status),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  project.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                
                                // Cost & Progress bar
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'BUDGET UTILIZATION',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w600,
                                            color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${currencyFormatter.format(project.spent)} / ${currencyFormatter.format(project.budget)}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${(project.progress * 100).toInt()}% Done',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: theme.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                AnimatedProgressBar(
                                  progress: project.progress,
                                  activeColor: project.spent > project.budget 
                                      ? Colors.redAccent 
                                      : theme.primaryColor,
                                ),
                                const SizedBox(height: 14),

                                // Timeline and team count info
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.calendar_month_outlined, size: 14, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${project.startDate} to ${project.endDate}',
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Icon(Icons.people_outline_rounded, size: 14, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${project.team.length} Members',
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _selectedFilter == value;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedFilter = value;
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
      case 'active':
        color = Colors.green;
        break;
      case 'completed':
        color = Colors.blue;
        break;
      case 'delayed':
        color = Colors.redAccent;
        break;
      case 'planning':
      default:
        color = Colors.orange;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showAddProjectDialog(context) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final budgetController = TextEditingController();
    final startController = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
    final endController = TextEditingController(text: DateTime.now().add(const Duration(days: 90)).toIso8601String().substring(0, 10));

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Add Construction Project'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Project Name')),
              const SizedBox(height: 12),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 12),
              TextField(
                controller: budgetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Allocated Budget (Rs.)'),
              ),
              const SizedBox(height: 12),
              TextField(controller: startController, decoration: const InputDecoration(labelText: 'Start Date (YYYY-MM-DD)')),
              const SizedBox(height: 12),
              TextField(controller: endController, decoration: const InputDecoration(labelText: 'End Date (YYYY-MM-DD)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              final bud = double.tryParse(budgetController.text) ?? 10000.0;

              final newProj = ProjectModel(
                id: Uuid().v4(),
                name: nameController.text.trim(),
                description: descController.text.trim(),
                budget: bud,
                spent: 0.0,
                progress: 0.0,
                status: 'planning',
                startDate: startController.text,
                endDate: endController.text,
                team: [
                  {'name': 'You', 'role': 'Project Owner', 'avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100'},
                ],
                tasks: [],
                milestones: [],
                risks: [],
                costEstimates: [
                  CostEstimateModel(category: 'Materials', estimated: bud * 0.5, actual: 0.0),
                  CostEstimateModel(category: 'Labor', estimated: bud * 0.35, actual: 0.0),
                  CostEstimateModel(category: 'Equipment', estimated: bud * 0.15, actual: 0.0),
                ],
                activities: [
                  ActivityLogModel(
                    time: DateTime.now().toIso8601String(),
                    userName: 'You',
                    message: 'Project created in planning phase.',
                  )
                ],
                attachments: [],
              );

              ref.read(projectListProvider.notifier).addProject(newProj);
              Navigator.pop(c);
            },
            child: const Text('Create'),
          )
        ],
      ),
    );
  }
}
