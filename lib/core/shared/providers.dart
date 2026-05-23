import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../services/hive_service.dart';
import 'models.dart';

// --- Theme Mode State Provider ---
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.dark) {
    _loadTheme();
  }

  void _loadTheme() {
    final box = Hive.box(HiveService.settingsBoxName);
    final themeStr = box.get('themeMode', defaultValue: 'dark');
    state = themeStr == 'light' ? ThemeMode.light : ThemeMode.dark;
  }

  void toggleTheme() {
    final box = Hive.box(HiveService.settingsBoxName);
    if (state == ThemeMode.dark) {
      state = ThemeMode.light;
      box.put('themeMode', 'light');
    } else {
      state = ThemeMode.dark;
      box.put('themeMode', 'dark');
    }
  }
}

// --- Auth State Provider ---
final authProvider = StateNotifierProvider<AuthNotifier, UserModel?>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<UserModel?> {
  AuthNotifier() : super(null) {
    _loadSession();
  }

  void _loadSession() {
    final settingsBox = Hive.box(HiveService.settingsBoxName);
    final usersBox = Hive.box(HiveService.usersBoxName);
    final currentEmail = settingsBox.get('currentUserEmail');
    if (currentEmail != null) {
      final userJson = usersBox.get(currentEmail);
      if (userJson != null) {
        state = UserModel.fromJson(Map<String, dynamic>.from(userJson));
      }
    }
  }

  bool get hasSeenOnboarding {
    final box = Hive.box(HiveService.settingsBoxName);
    return box.get('hasSeenOnboarding', defaultValue: false);
  }

  void completeOnboarding() {
    final box = Hive.box(HiveService.settingsBoxName);
    box.put('hasSeenOnboarding', true);
  }

  Future<bool> login(String email, String password) async {
    final usersBox = Hive.box(HiveService.usersBoxName);
    final settingsBox = Hive.box(HiveService.settingsBoxName);

    if (usersBox.containsKey(email)) {
      final userMap = Map<String, dynamic>.from(usersBox.get(email));
      if (userMap['password'] == password) {
        final user = UserModel.fromJson(userMap);
        state = user;
        await settingsBox.put('currentUserEmail', email);
        return true;
      }
    }
    return false;
  }

  Future<bool> register(String name, String email, String password, String role) async {
    final usersBox = Hive.box(HiveService.usersBoxName);
    final settingsBox = Hive.box(HiveService.settingsBoxName);

    if (usersBox.containsKey(email)) {
      return false; // User already exists
    }

    final newUser = {
      'id': Uuid().v4(),
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150', // Default avatar
      'createdAt': DateTime.now().toIso8601String(),
    };

    await usersBox.put(email, newUser);
    state = UserModel.fromJson(newUser);
    await settingsBox.put('currentUserEmail', email);
    return true;
  }

  Future<void> logout() async {
    final settingsBox = Hive.box(HiveService.settingsBoxName);
    await settingsBox.delete('currentUserEmail');
    state = null;
  }
}

// --- Projects State Provider ---
final projectListProvider = StateNotifierProvider<ProjectListNotifier, List<ProjectModel>>((ref) {
  return ProjectListNotifier();
});

class ProjectListNotifier extends StateNotifier<List<ProjectModel>> {
  ProjectListNotifier() : super([]) {
    _loadProjects();
  }

  void _loadProjects() {
    final box = Hive.box(HiveService.projectsBoxName);
    final list = box.values.map((e) {
      return ProjectModel.fromJson(Map<String, dynamic>.from(e));
    }).toList();
    state = list;
  }

  Future<void> addProject(ProjectModel project) async {
    final box = Hive.box(HiveService.projectsBoxName);
    await box.put(project.id, project.toJson());
    state = [...state, project];
  }

  Future<void> updateProject(ProjectModel project) async {
    final box = Hive.box(HiveService.projectsBoxName);
    await box.put(project.id, project.toJson());
    state = [
      for (final p in state)
        if (p.id == project.id) project else p
    ];
  }

  Future<void> deleteProject(String projectId) async {
    final box = Hive.box(HiveService.projectsBoxName);
    await box.delete(projectId);
    state = state.where((p) => p.id != projectId).toList();
  }

  Future<void> toggleTaskStatus(String projectId, String taskId) async {
    final project = state.firstWhere((p) => p.id == projectId);
    final updatedTasks = project.tasks.map((task) {
      if (task.id == taskId) {
        String nextStatus;
        if (task.status == 'todo') {
          nextStatus = 'in_progress';
        } else if (task.status == 'in_progress') {
          nextStatus = 'completed';
        } else {
          nextStatus = 'todo';
        }
        return task.copyWith(status: nextStatus);
      }
      return task;
    }).toList();

    // Re-calculate progress
    final completedCount = updatedTasks.where((t) => t.status == 'completed').length;
    final totalCount = updatedTasks.length;
    final double newProgress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    // Log Activity
    final updatedActivities = [
      ActivityLogModel(
        time: DateTime.now().toIso8601String(),
        userName: 'You',
        message: 'Updated task status of "${project.tasks.firstWhere((t) => t.id == taskId).title}"',
      ),
      ...project.activities
    ];

    final updatedProject = project.copyWith(
      tasks: updatedTasks,
      progress: newProgress,
      activities: updatedActivities,
    );

    await updateProject(updatedProject);
  }

  Future<void> addTask(String projectId, TaskModel task) async {
    final project = state.firstWhere((p) => p.id == projectId);
    final updatedTasks = [...project.tasks, task];
    
    // Re-calculate progress
    final completedCount = updatedTasks.where((t) => t.status == 'completed').length;
    final totalCount = updatedTasks.length;
    final double newProgress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    final updatedProject = project.copyWith(
      tasks: updatedTasks,
      progress: newProgress,
      activities: [
        ActivityLogModel(
          time: DateTime.now().toIso8601String(),
          userName: 'You',
          message: 'Created task "${task.title}"',
        ),
        ...project.activities
      ]
    );

    await updateProject(updatedProject);
  }
}

// --- CRM Leads State Provider ---
final leadListProvider = StateNotifierProvider<LeadListNotifier, List<LeadModel>>((ref) {
  return LeadListNotifier();
});

class LeadListNotifier extends StateNotifier<List<LeadModel>> {
  LeadListNotifier() : super([]) {
    _loadLeads();
  }

  void _loadLeads() {
    final box = Hive.box(HiveService.crmBoxName);
    state = box.values.map((e) => LeadModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> addLead(LeadModel lead) async {
    final box = Hive.box(HiveService.crmBoxName);
    await box.put(lead.id, lead.toJson());
    state = [...state, lead];
  }

  Future<void> updateLead(LeadModel lead) async {
    final box = Hive.box(HiveService.crmBoxName);
    await box.put(lead.id, lead.toJson());
    state = [
      for (final l in state)
        if (l.id == lead.id) lead else l
    ];
  }

  Future<void> deleteLead(String leadId) async {
    final box = Hive.box(HiveService.crmBoxName);
    await box.delete(leadId);
    state = state.where((l) => l.id != leadId).toList();
  }

  Future<void> addTimelineLog(String leadId, String title, String desc, String type) async {
    final lead = state.firstWhere((l) => l.id == leadId);
    final newTimeline = LeadTimelineModel(
      time: DateTime.now().toIso8601String(),
      type: type,
      title: title,
      desc: desc,
    );
    final updatedLead = lead.copyWith(
      timeline: [newTimeline, ...lead.timeline],
    );
    await updateLead(updatedLead);
  }
}

// --- Inventory State Provider ---
final inventoryListProvider = StateNotifierProvider<InventoryListNotifier, List<InventoryItemModel>>((ref) {
  return InventoryListNotifier();
});

class InventoryListNotifier extends StateNotifier<List<InventoryItemModel>> {
  InventoryListNotifier() : super([]) {
    _loadInventory();
  }

  void _loadInventory() {
    final box = Hive.box(HiveService.inventoryBoxName);
    state = box.values.map((e) => InventoryItemModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> addItem(InventoryItemModel item) async {
    final box = Hive.box(HiveService.inventoryBoxName);
    await box.put(item.id, item.toJson());
    state = [...state, item];
  }

  Future<void> updateItem(InventoryItemModel item) async {
    final box = Hive.box(HiveService.inventoryBoxName);
    await box.put(item.id, item.toJson());
    state = [
      for (final i in state)
        if (i.id == item.id) item else i
    ];
  }

  Future<void> deleteItem(String itemId) async {
    final box = Hive.box(HiveService.inventoryBoxName);
    await box.delete(itemId);
    state = state.where((i) => i.id != itemId).toList();
  }

  Future<void> dispatchStock(String itemId, double qty, String reference) async {
    final item = state.firstWhere((i) => i.id == itemId);
    final newQty = (item.stock - qty).clamp(0.0, double.infinity);
    final log = InventoryHistoryModel(
      time: DateTime.now().toIso8601String(),
      type: 'out',
      quantity: qty,
      reference: reference,
    );
    final updatedItem = item.copyWith(
      stock: newQty,
      lastUpdated: DateTime.now().toIso8601String(),
      history: [log, ...item.history],
    );
    await updateItem(updatedItem);
  }

  Future<void> receiveStock(String itemId, double qty, String reference) async {
    final item = state.firstWhere((i) => i.id == itemId);
    final newQty = item.stock + qty;
    final log = InventoryHistoryModel(
      time: DateTime.now().toIso8601String(),
      type: 'in',
      quantity: qty,
      reference: reference,
    );
    final updatedItem = item.copyWith(
      stock: newQty,
      lastUpdated: DateTime.now().toIso8601String(),
      history: [log, ...item.history],
    );
    await updateItem(updatedItem);
  }
}

// --- Finance State Provider ---
final financeListProvider = StateNotifierProvider<FinanceListNotifier, List<FinanceRecordModel>>((ref) {
  return FinanceListNotifier();
});

class FinanceListNotifier extends StateNotifier<List<FinanceRecordModel>> {
  FinanceListNotifier() : super([]) {
    _loadFinance();
  }

  void _loadFinance() {
    final box = Hive.box(HiveService.financeBoxName);
    state = box.values.map((e) => FinanceRecordModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> addRecord(FinanceRecordModel record) async {
    final box = Hive.box(HiveService.financeBoxName);
    await box.put(record.id, record.toJson());
    state = [...state, record];
  }

  Future<void> updateRecord(FinanceRecordModel record) async {
    final box = Hive.box(HiveService.financeBoxName);
    await box.put(record.id, record.toJson());
    state = [
      for (final r in state)
        if (r.id == record.id) record else r
    ];
  }

  Future<void> deleteRecord(String recordId) async {
    final box = Hive.box(HiveService.financeBoxName);
    await box.delete(recordId);
    state = state.where((r) => r.id != recordId).toList();
  }

  Future<void> approveRecord(String recordId) async {
    final record = state.firstWhere((r) => r.id == recordId);
    final updated = record.copyWith(status: record.type == 'invoice' ? 'paid' : 'approved');
    await updateRecord(updated);
  }
}

// --- Notifications State Provider ---
final notificationListProvider = StateNotifierProvider<NotificationListNotifier, List<NotificationModel>>((ref) {
  return NotificationListNotifier();
});

class NotificationListNotifier extends StateNotifier<List<NotificationModel>> {
  NotificationListNotifier() : super([]) {
    _loadNotifications();
  }

  void _loadNotifications() {
    final box = Hive.box(HiveService.notificationsBoxName);
    state = box.values.map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> markAsRead(String id) async {
    final notif = state.firstWhere((n) => n.id == id);
    final updated = notif.copyWith(isRead: true);
    final box = Hive.box(HiveService.notificationsBoxName);
    await box.put(id, updated.toJson());
    state = [
      for (final n in state)
        if (n.id == id) updated else n
    ];
  }

  Future<void> clearAll() async {
    final box = Hive.box(HiveService.notificationsBoxName);
    await box.clear();
    state = [];
  }

  Future<void> addNotification(String title, String message, String type) async {
    final id = Uuid().v4();
    final notif = NotificationModel(
      id: id,
      title: title,
      message: message,
      time: DateTime.now().toIso8601String(),
      isRead: false,
      type: type,
    );
    final box = Hive.box(HiveService.notificationsBoxName);
    await box.put(id, notif.toJson());
    state = [notif, ...state];
  }
}

// Global helper to trigger seed resets (Useful for testing)
Future<void> resetAllDatabaseData(WidgetRef ref) async {
  await Hive.box(HiveService.settingsBoxName).clear();
  await Hive.box(HiveService.usersBoxName).clear();
  await Hive.box(HiveService.projectsBoxName).clear();
  await Hive.box(HiveService.crmBoxName).clear();
  await Hive.box(HiveService.inventoryBoxName).clear();
  await Hive.box(HiveService.financeBoxName).clear();
  await Hive.box(HiveService.notificationsBoxName).clear();
  
  // Re-init Hive service to seed
  await HiveService.init();

  // Reload all states in providers
  ref.read(themeProvider.notifier)._loadTheme();
  ref.read(authProvider.notifier)._loadSession();
  ref.read(projectListProvider.notifier)._loadProjects();
  ref.read(leadListProvider.notifier)._loadLeads();
  ref.read(inventoryListProvider.notifier)._loadInventory();
  ref.read(financeListProvider.notifier)._loadFinance();
  ref.read(notificationListProvider.notifier)._loadNotifications();
}
