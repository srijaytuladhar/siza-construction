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

class ProjectDetailScreen extends ConsumerStatefulWidget {
  final String projectId;

  const ProjectDetailScreen({
    super.key,
    required this.projectId,
  });

  @override
  ConsumerState<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends ConsumerState<ProjectDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final projects = ref.watch(projectListProvider);

    // Find current project
    final project = projects.firstWhere(
      (p) => p.id == widget.projectId,
      orElse: () => const ProjectModel(
        id: '',
        name: 'Project Not Found',
        description: '',
        budget: 0,
        spent: 0,
        progress: 0,
        status: '',
        startDate: '',
        endDate: '',
        team: [],
        tasks: [],
        milestones: [],
        risks: [],
        costEstimates: [],
        activities: [],
        attachments: [],
      ),
    );

    if (project.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Project not found in local workspace.', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => context.pop(), child: const Text('Back')),
            ],
          ),
        ),
      );
    }

    final currencyFormatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(project.name, style: const TextStyle(overflow: TextOverflow.ellipsis)),
        actions: [
          // Delete option
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            onPressed: () {
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Delete Project'),
                  content: Text('Are you sure you want to permanently delete "${project.name}"?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () {
                        ref.read(projectListProvider.notifier).deleteProject(project.id);
                        Navigator.pop(c); // pop dialog
                        context.pop(); // pop screen
                      },
                      child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.primaryColor,
          unselectedLabelColor: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          indicatorColor: theme.primaryColor,
          tabs: const [
            Tab(text: 'Overview & Costs'),
            Tab(text: 'Tasks Board'),
            Tab(text: 'Milestones & Risks'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(context, ref, project, currencyFormatter),
          _buildTasksTab(context, ref, project),
          _buildMilestonesTab(context, ref, project),
        ],
      ),
    );
  }

  // --- TAB 1: OVERVIEW & COSTS ---
  Widget _buildOverviewTab(context, WidgetRef ref, ProjectModel project, NumberFormat currencyFormatter) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Row
          Row(
            children: [
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('TOTAL BUDGET', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(currencyFormatter.format(project.budget), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                      const Text('ACTUAL SPENT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        currencyFormatter.format(project.spent),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: project.spent > project.budget ? Colors.redAccent : Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Completion bar
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Project Progress', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('${(project.progress * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 10),
                AnimatedProgressBar(progress: project.progress),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Cost Estimates breakdown bar chart
          const Text('Cost Breakdown (Estimates vs Actual)', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildCostsChart(context, project),
          const SizedBox(height: 24),

          // Team section
          const Text('Project Team Members', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: project.team.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              final member = project.team[idx];
              return GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundImage: NetworkImage(member['avatar'] ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(member['name'] ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                          Text(member['role'] ?? '', style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          // Mock attachments
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Project Files', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: () => _uploadMockFile(ref, project),
                icon: const Icon(Icons.upload_file_rounded, size: 16),
                label: const Text('Add Document', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (project.attachments.isEmpty)
            const GlassCard(
              child: Center(child: Text('No layout plans or invoices uploaded.', style: TextStyle(fontSize: 12))),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: project.attachments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, idx) {
                final file = project.attachments[idx];
                return GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.picture_as_pdf_outlined, color: Colors.redAccent, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(file.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            Text('${file.size} • Uploaded by ${file.uploadedBy}', style: TextStyle(fontSize: 10, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCostsChart(context, ProjectModel project) {
    if (project.costEstimates.isEmpty) {
      return const GlassCard(child: Center(child: Text('No cost estimations logged.')));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      height: 220,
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
                  final idx = val.toInt();
                  if (idx >= 0 && idx < project.costEstimates.length) {
                    final cat = project.costEstimates[idx].category;
                    return Text(cat.length > 8 ? '${cat.substring(0, 7)}..' : cat, style: const TextStyle(fontSize: 9));
                  }
                  return const Text('');
                },
                reservedSize: 22,
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(project.costEstimates.length, (idx) {
            final cost = project.costEstimates[idx];
            return BarChartGroupData(
              x: idx,
              barRods: [
                BarChartRodData(
                  toY: cost.estimated,
                  color: Colors.blueAccent.withOpacity(0.8),
                  width: 10,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: cost.actual,
                  color: Colors.purpleAccent.withOpacity(0.8),
                  width: 10,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  void _uploadMockFile(WidgetRef ref, ProjectModel project) {
    final mockFiles = [
      AttachmentModel(name: 'Soil_Structure_Analysis.pdf', size: '2.4 MB', uploadedBy: 'You'),
      AttachmentModel(name: 'Material_Invoices_May.pdf', size: '1.2 MB', uploadedBy: 'You'),
      AttachmentModel(name: 'Gantt_Chart_Schedules.pdf', size: '4.8 MB', uploadedBy: 'You'),
    ];
    final file = mockFiles[project.attachments.length % mockFiles.length];
    
    final updated = project.copyWith(
      attachments: [...project.attachments, file],
      activities: [
        ActivityLogModel(
          time: DateTime.now().toIso8601String(),
          userName: 'You',
          message: 'Uploaded document file "${file.name}"',
        ),
        ...project.activities
      ],
    );

    ref.read(projectListProvider.notifier).updateProject(updated);
  }

  // --- TAB 2: KANBAN BOARD ---
  Widget _buildTasksTab(context, WidgetRef ref, ProjectModel project) {
    final todoTasks = project.tasks.where((t) => t.status == 'todo').toList();
    final inProgressTasks = project.tasks.where((t) => t.status == 'in_progress').toList();
    final completedTasks = project.tasks.where((t) => t.status == 'completed').toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildKanbanColumn(context, ref, project.id, 'To Do', todoTasks, Colors.orange),
                  _buildKanbanColumn(context, ref, project.id, 'In Progress', inProgressTasks, Colors.blue),
                  _buildKanbanColumn(context, ref, project.id, 'Completed', completedTasks, Colors.green),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 90.0, top: 12),
            child: Text(
              'TIP: Tap on a task card to move it forward to the next stage.',
              style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKanbanColumn(
    context,
    WidgetRef ref,
    String projectId,
    String columnName,
    List<TaskModel> tasks,
    Color columnColor,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: 280,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff121826).withOpacity(0.5) : const Color(0xfff1f5f9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xff1b2336) : const Color(0xffe2e8f0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Column Header
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: columnColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text(columnName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xff1b2336) : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${tasks.length}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          
          // Task Lists
          Expanded(
            child: tasks.isEmpty
                ? const Center(child: Text('No tasks in list', style: TextStyle(fontSize: 12)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: tasks.length,
                    itemBuilder: (context, idx) {
                      final task = tasks[idx];
                      return GestureDetector(
                        onTap: () {
                          // Tap to toggle status
                          ref.read(projectListProvider.notifier).toggleTaskStatus(projectId, task.id);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildPriorityChip(task.priority),
                                    Text(
                                      task.dueDate,
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  task.title,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.assignment_ind_outlined, size: 12),
                                        const SizedBox(width: 4),
                                        Text(task.assignedTo, style: const TextStyle(fontSize: 10)),
                                      ],
                                    ),
                                    Icon(
                                      task.status == 'completed'
                                          ? Icons.check_circle
                                          : (task.status == 'in_progress' ? Icons.hourglass_top : Icons.play_circle),
                                      size: 14,
                                      color: columnColor,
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

  Widget _buildPriorityChip(String priority) {
    Color color;
    switch (priority) {
      case 'high':
        color = Colors.redAccent;
        break;
      case 'medium':
        color = Colors.blue;
        break;
      case 'low':
      default:
        color = Colors.grey;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold),
      ),
    );
  }

  // --- TAB 3: MILESTONES & RISKS ---
  Widget _buildMilestonesTab(context, WidgetRef ref, ProjectModel project) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add Milestone Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Project Milestones', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.add_task, size: 20),
                onPressed: () => _showAddMilestoneDialog(ref, project),
              )
            ],
          ),
          const SizedBox(height: 8),
          
          if (project.milestones.isEmpty)
            const GlassCard(child: Center(child: Text('No milestones created.')))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: project.milestones.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, idx) {
                final milestone = project.milestones[idx];
                return GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Checkbox(
                        value: milestone.isCompleted,
                        activeColor: Theme.of(context).primaryColor,
                        onChanged: (val) {
                          if (val != null) {
                            _toggleMilestone(ref, project, milestone.id, val);
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              milestone.title,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                decoration: milestone.isCompleted ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            Text('Target completion: ${milestone.targetDate}', style: TextStyle(fontSize: 10, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 24),

          // Risks
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Risk Assessment Register', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.warning_amber_rounded, size: 20),
                onPressed: () => _showAddRiskDialog(ref, project),
              )
            ],
          ),
          const SizedBox(height: 8),
          
          if (project.risks.isEmpty)
            const GlassCard(child: Center(child: Text('No project risk parameters identified.')))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: project.risks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final risk = project.risks[idx];
                return GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(risk.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          _buildRiskSeverityBadge(risk.severity),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Mitigation Strategy:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                      const SizedBox(height: 2),
                      Text(risk.mitigation, style: const TextStyle(fontSize: 12, height: 1.3)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Status: ${risk.status.toUpperCase()}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: risk.status == 'mitigated' ? Colors.green : Colors.redAccent)),
                          TextButton(
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
                            onPressed: () => _toggleRiskStatus(ref, project, risk.id),
                            child: Text(risk.status == 'mitigated' ? 'Mark Active' : 'Mark Mitigated', style: const TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildRiskSeverityBadge(String severity) {
    Color color = severity == 'high' ? Colors.redAccent : (severity == 'medium' ? Colors.orange : Colors.grey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
      child: Text(severity.toUpperCase(), style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold)),
    );
  }

  void _toggleMilestone(WidgetRef ref, ProjectModel project, String id, bool isCompleted) {
    final updatedList = project.milestones.map((m) {
      if (m.id == id) {
        return m.copyWith(isCompleted: isCompleted);
      }
      return m;
    }).toList();

    final updatedProject = project.copyWith(
      milestones: updatedList,
      activities: [
        ActivityLogModel(
          time: DateTime.now().toIso8601String(),
          userName: 'You',
          message: 'Marked milestone "${project.milestones.firstWhere((m) => m.id == id).title}" as ${isCompleted ? 'completed' : 'pending'}',
        ),
        ...project.activities
      ],
    );

    ref.read(projectListProvider.notifier).updateProject(updatedProject);
  }

  void _toggleRiskStatus(WidgetRef ref, ProjectModel project, String id) {
    final updatedList = project.risks.map((r) {
      if (r.id == id) {
        return r.copyWith(status: r.status == 'mitigated' ? 'active' : 'mitigated');
      }
      return r;
    }).toList();

    ref.read(projectListProvider.notifier).updateProject(project.copyWith(risks: updatedList));
  }

  void _showAddMilestoneDialog(WidgetRef ref, ProjectModel project) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Add Milestone'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Milestone Title')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (controller.text.isEmpty) return;
              final newM = MilestoneModel(
                id: Uuid().v4(),
                title: controller.text,
                isCompleted: false,
                targetDate: DateTime.now().add(const Duration(days: 30)).toIso8601String().substring(0, 10),
              );
              final updated = project.copyWith(milestones: [...project.milestones, newM]);
              ref.read(projectListProvider.notifier).updateProject(updated);
              Navigator.pop(c);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddRiskDialog(WidgetRef ref, ProjectModel project) {
    final titleController = TextEditingController();
    final mitController = TextEditingController();
    String severity = 'medium';

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Log Risk Parameters'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Risk Description')),
              const SizedBox(height: 12),
              TextField(controller: mitController, decoration: const InputDecoration(labelText: 'Mitigation Plan')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: severity,
                decoration: const InputDecoration(labelText: 'Severity'),
                items: ['low', 'medium', 'high'].map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => severity = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                if (titleController.text.isEmpty) return;
                final newR = RiskModel(
                  id: Uuid().v4(),
                  title: titleController.text,
                  mitigation: mitController.text.isEmpty ? 'N/A' : mitController.text,
                  severity: severity,
                  status: 'active',
                );
                final updated = project.copyWith(risks: [...project.risks, newR]);
                ref.read(projectListProvider.notifier).updateProject(updated);
                Navigator.pop(c);
              },
              child: const Text('Log Risk'),
            ),
          ],
        ),
      ),
    );
  }
}
