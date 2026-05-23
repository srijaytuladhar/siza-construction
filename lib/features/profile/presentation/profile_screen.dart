import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/shared/custom_widgets.dart';
import '../../../../core/shared/glass_card.dart';
import '../../../../core/shared/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(context, ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Watch states
    final user = ref.watch(authProvider);
    final projects = ref.watch(projectListProvider);
    final leads = ref.watch(leadListProvider);
    final finance = ref.watch(financeListProvider);
    final themeMode = ref.watch(themeProvider);

    // Calc totals
    final activeProjs = projects.where((p) => p.status == 'active').length;
    final totalLeads = leads.length;
    final pendingApprovals = finance.where((f) => f.status == 'pending').length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Workspace Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User profile card
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 46,
                    backgroundImage: NetworkImage(
                      user?.avatar ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.name ?? 'Surya Poudel',
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    user?.email ?? 'manager@sizaconstruction.com',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      user?.role ?? 'Project Manager',
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Operational stats summary grid
            const Text('Local Workspace Data', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatCard('Active Proj', '$activeProjs', Colors.blue),
                const SizedBox(width: 10),
                _buildStatCard('CRM Leads', '$totalLeads', Colors.purple),
                const SizedBox(width: 10),
                _buildStatCard('Pending Bills', '$pendingApprovals', Colors.orange),
              ],
            ),
            const SizedBox(height: 28),

            // Settings options
            const Text('Application Preferences', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  // Theme Selector
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.palette_outlined, color: Colors.blueAccent),
                    title: const Text('Dark Theme Mode', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Adjust visual appearance for low light', style: TextStyle(fontSize: 11)),
                    trailing: Switch(
                      value: themeMode == ThemeMode.dark,
                      activeColor: theme.primaryColor,
                      onChanged: (val) {
                        ref.read(themeProvider.notifier).toggleTheme();
                      },
                    ),
                  ),
                  const Divider(height: 16),
                  
                  // Database reset
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.settings_backup_restore_rounded, color: Colors.orange),
                    title: const Text('Re-seed Database', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Clear local logs and load seed data', style: TextStyle(fontSize: 11)),
                    onTap: () => _triggerSeedReset(context, ref),
                  ),
                  const Divider(height: 16),

                  // Legal info
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.info_outline_rounded, color: Colors.grey),
                    title: const Text('System Information', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Siza Construction Mobile Client v1.0.0', style: TextStyle(fontSize: 11)),
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'Siza Construction',
                        applicationVersion: '1.0.0 (Offline Prototype)',
                        applicationIcon: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/icon/app_icon.png',
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                          ),
                        ),
                        children: [
                          const Text('Developed by Srijay Tuladhar. Recreated as a high-fidelity offline prototype.'),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Logout action
            CustomButton(
              text: 'Log Out Session',
              isPrimary: false,
              onPressed: () {
                ref.read(authProvider.notifier).logout();
                context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _triggerSeedReset(context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Reset Database'),
        content: const Text('This action will erase all custom tasks, dispatches, transactions, and leads, and restore the original seed data. Continue?'),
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
            child: const Text('Reset Data', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
