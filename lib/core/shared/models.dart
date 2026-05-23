import 'package:flutter/foundation.dart';

@immutable
class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String avatar;
  final String createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.avatar,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      avatar: json['avatar'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'avatar': avatar,
        'createdAt': createdAt,
      };

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? avatar,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@immutable
class TaskModel {
  final String id;
  final String title;
  final String status; // todo, in_progress, completed
  final String priority; // low, medium, high
  final String assignedTo;
  final String dueDate;

  const TaskModel({
    required this.id,
    required this.title,
    required this.status,
    required this.priority,
    required this.assignedTo,
    required this.dueDate,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      status: json['status'] ?? 'todo',
      priority: json['priority'] ?? 'medium',
      assignedTo: json['assignedTo'] ?? '',
      dueDate: json['dueDate'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'status': status,
        'priority': priority,
        'assignedTo': assignedTo,
        'dueDate': dueDate,
      };

  TaskModel copyWith({
    String? id,
    String? title,
    String? status,
    String? priority,
    String? assignedTo,
    String? dueDate,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assignedTo: assignedTo ?? this.assignedTo,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}

@immutable
class MilestoneModel {
  final String id;
  final String title;
  final bool isCompleted;
  final String targetDate;

  const MilestoneModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.targetDate,
  });

  factory MilestoneModel.fromJson(Map<String, dynamic> json) {
    return MilestoneModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      targetDate: json['targetDate'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
        'targetDate': targetDate,
      };

  MilestoneModel copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    String? targetDate,
  }) {
    return MilestoneModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      targetDate: targetDate ?? this.targetDate,
    );
  }
}

@immutable
class RiskModel {
  final String id;
  final String title;
  final String severity; // low, medium, high
  final String status; // active, mitigated
  final String mitigation;

  const RiskModel({
    required this.id,
    required this.title,
    required this.severity,
    required this.status,
    required this.mitigation,
  });

  factory RiskModel.fromJson(Map<String, dynamic> json) {
    return RiskModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      severity: json['severity'] ?? 'medium',
      status: json['status'] ?? 'active',
      mitigation: json['mitigation'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'severity': severity,
        'status': status,
        'mitigation': mitigation,
      };

  RiskModel copyWith({
    String? id,
    String? title,
    String? severity,
    String? status,
    String? mitigation,
  }) {
    return RiskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      mitigation: mitigation ?? this.mitigation,
    );
  }
}

@immutable
class CostEstimateModel {
  final String category;
  final double estimated;
  final double actual;

  const CostEstimateModel({
    required this.category,
    required this.estimated,
    required this.actual,
  });

  factory CostEstimateModel.fromJson(Map<String, dynamic> json) {
    return CostEstimateModel(
      category: json['category'] ?? '',
      estimated: (json['estimated'] as num?)?.toDouble() ?? 0.0,
      actual: (json['actual'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'category': category,
        'estimated': estimated,
        'actual': actual,
      };
}

@immutable
class ActivityLogModel {
  final String time;
  final String userName;
  final String message;

  const ActivityLogModel({
    required this.time,
    required this.userName,
    required this.message,
  });

  factory ActivityLogModel.fromJson(Map<String, dynamic> json) {
    return ActivityLogModel(
      time: json['time'] ?? '',
      userName: json['userName'] ?? '',
      message: json['message'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'time': time,
        'userName': userName,
        'message': message,
      };
}

@immutable
class AttachmentModel {
  final String name;
  final String size;
  final String uploadedBy;

  const AttachmentModel({
    required this.name,
    required this.size,
    required this.uploadedBy,
  });

  factory AttachmentModel.fromJson(Map<String, dynamic> json) {
    return AttachmentModel(
      name: json['name'] ?? '',
      size: json['size'] ?? '',
      uploadedBy: json['uploadedBy'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'size': size,
        'uploadedBy': uploadedBy,
      };
}

@immutable
class ProjectModel {
  final String id;
  final String name;
  final String description;
  final double budget;
  final double spent;
  final double progress;
  final String status; // active, completed, delayed, planning
  final String startDate;
  final String endDate;
  final List<Map<String, String>> team;
  final List<TaskModel> tasks;
  final List<MilestoneModel> milestones;
  final List<RiskModel> risks;
  final List<CostEstimateModel> costEstimates;
  final List<ActivityLogModel> activities;
  final List<AttachmentModel> attachments;

  const ProjectModel({
    required this.id,
    required this.name,
    required this.description,
    required this.budget,
    required this.spent,
    required this.progress,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.team,
    required this.tasks,
    required this.milestones,
    required this.risks,
    required this.costEstimates,
    required this.activities,
    required this.attachments,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      budget: (json['budget'] as num?)?.toDouble() ?? 0.0,
      spent: (json['spent'] as num?)?.toDouble() ?? 0.0,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'planning',
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      team: (json['team'] as List? ?? [])
          .map((e) => Map<String, String>.from(e as Map))
          .toList(),
      tasks: (json['tasks'] as List? ?? [])
          .map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      milestones: (json['milestones'] as List? ?? [])
          .map((e) => MilestoneModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      risks: (json['risks'] as List? ?? [])
          .map((e) => RiskModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      costEstimates: (json['costEstimates'] as List? ?? [])
          .map((e) => CostEstimateModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      activities: (json['activities'] as List? ?? [])
          .map((e) => ActivityLogModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      attachments: (json['attachments'] as List? ?? [])
          .map((e) => AttachmentModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'budget': budget,
        'spent': spent,
        'progress': progress,
        'status': status,
        'startDate': startDate,
        'endDate': endDate,
        'team': team,
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'milestones': milestones.map((e) => e.toJson()).toList(),
        'risks': risks.map((e) => e.toJson()).toList(),
        'costEstimates': costEstimates.map((e) => e.toJson()).toList(),
        'activities': activities.map((e) => e.toJson()).toList(),
        'attachments': attachments.map((e) => e.toJson()).toList(),
      };

  ProjectModel copyWith({
    String? id,
    String? name,
    String? description,
    double? budget,
    double? spent,
    double? progress,
    String? status,
    String? startDate,
    String? endDate,
    List<Map<String, String>>? team,
    List<TaskModel>? tasks,
    List<MilestoneModel>? milestones,
    List<RiskModel>? risks,
    List<CostEstimateModel>? costEstimates,
    List<ActivityLogModel>? activities,
    List<AttachmentModel>? attachments,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      budget: budget ?? this.budget,
      spent: spent ?? this.spent,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      team: team ?? this.team,
      tasks: tasks ?? this.tasks,
      milestones: milestones ?? this.milestones,
      risks: risks ?? this.risks,
      costEstimates: costEstimates ?? this.costEstimates,
      activities: activities ?? this.activities,
      attachments: attachments ?? this.attachments,
    );
  }
}

@immutable
class LeadTimelineModel {
  final String time;
  final String type; // call, email, meeting, document, finance, notification
  final String title;
  final String desc;

  const LeadTimelineModel({
    required this.time,
    required this.type,
    required this.title,
    required this.desc,
  });

  factory LeadTimelineModel.fromJson(Map<String, dynamic> json) {
    return LeadTimelineModel(
      time: json['time'] ?? '',
      type: json['type'] ?? 'call',
      title: json['title'] ?? '',
      desc: json['desc'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'time': time,
        'type': type,
        'title': title,
        'desc': desc,
      };
}

@immutable
class LeadModel {
  final String id;
  final String company;
  final double value;
  final String status; // new, qualified, proposal_sent, negotiation, won, lost
  final String contactName;
  final String email;
  final String phone;
  final String source;
  final String notes;
  final String? nextFollowUp;
  final List<LeadTimelineModel> timeline;

  const LeadModel({
    required this.id,
    required this.company,
    required this.value,
    required this.status,
    required this.contactName,
    required this.email,
    required this.phone,
    required this.source,
    required this.notes,
    this.nextFollowUp,
    required this.timeline,
  });

  factory LeadModel.fromJson(Map<String, dynamic> json) {
    return LeadModel(
      id: json['id'] ?? '',
      company: json['company'] ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'new',
      contactName: json['contactName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      source: json['source'] ?? '',
      notes: json['notes'] ?? '',
      nextFollowUp: json['nextFollowUp'],
      timeline: (json['timeline'] as List? ?? [])
          .map((e) => LeadTimelineModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'company': company,
        'value': value,
        'status': status,
        'contactName': contactName,
        'email': email,
        'phone': phone,
        'source': source,
        'notes': notes,
        'nextFollowUp': nextFollowUp,
        'timeline': timeline.map((e) => e.toJson()).toList(),
      };

  LeadModel copyWith({
    String? id,
    String? company,
    double? value,
    String? status,
    String? contactName,
    String? email,
    String? phone,
    String? source,
    String? notes,
    String? nextFollowUp,
    List<LeadTimelineModel>? timeline,
  }) {
    return LeadModel(
      id: id ?? this.id,
      company: company ?? this.company,
      value: value ?? this.value,
      status: status ?? this.status,
      contactName: contactName ?? this.contactName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      nextFollowUp: nextFollowUp ?? this.nextFollowUp,
      timeline: timeline ?? this.timeline,
    );
  }
}

@immutable
class InventoryHistoryModel {
  final String time;
  final String type; // in, out
  final double quantity;
  final String reference;

  const InventoryHistoryModel({
    required this.time,
    required this.type,
    required this.quantity,
    required this.reference,
  });

  factory InventoryHistoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryHistoryModel(
      time: json['time'] ?? '',
      type: json['type'] ?? 'in',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      reference: json['reference'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'time': time,
        'type': type,
        'quantity': quantity,
        'reference': reference,
      };
}

@immutable
class InventoryItemModel {
  final String id;
  final String name;
  final String category;
  final double stock;
  final double minStock;
  final String unit;
  final String warehouse;
  final String lastUpdated;
  final List<InventoryHistoryModel> history;

  const InventoryItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.stock,
    required this.minStock,
    required this.unit,
    required this.warehouse,
    required this.lastUpdated,
    required this.history,
  });

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    return InventoryItemModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      stock: (json['stock'] as num?)?.toDouble() ?? 0.0,
      minStock: (json['minStock'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] ?? '',
      warehouse: json['warehouse'] ?? '',
      lastUpdated: json['lastUpdated'] ?? '',
      history: (json['history'] as List? ?? [])
          .map((e) => InventoryHistoryModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'stock': stock,
        'minStock': minStock,
        'unit': unit,
        'warehouse': warehouse,
        'lastUpdated': lastUpdated,
        'history': history.map((e) => e.toJson()).toList(),
      };

  InventoryItemModel copyWith({
    String? id,
    String? name,
    String? category,
    double? stock,
    double? minStock,
    String? unit,
    String? warehouse,
    String? lastUpdated,
    List<InventoryHistoryModel>? history,
  }) {
    return InventoryItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      unit: unit ?? this.unit,
      warehouse: warehouse ?? this.warehouse,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      history: history ?? this.history,
    );
  }
}

@immutable
class FinanceRecordModel {
  final String id;
  final String type; // invoice, expense
  final String? invoiceNumber;
  final String? expenseNumber;
  final String project;
  final String party;
  final double amount;
  final String category; // Materials, Labor, Equipment, Consultancy, etc.
  final String status; // paid, pending, draft, approved, rejected
  final String date;
  final String? dueDate;
  final String description;
  final String? attachment;

  const FinanceRecordModel({
    required this.id,
    required this.type,
    this.invoiceNumber,
    this.expenseNumber,
    required this.project,
    required this.party,
    required this.amount,
    required this.category,
    required this.status,
    required this.date,
    this.dueDate,
    required this.description,
    this.attachment,
  });

  factory FinanceRecordModel.fromJson(Map<String, dynamic> json) {
    return FinanceRecordModel(
      id: json['id'] ?? '',
      type: json['type'] ?? 'expense',
      invoiceNumber: json['invoiceNumber'],
      expenseNumber: json['expenseNumber'],
      project: json['project'] ?? '',
      party: json['party'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? '',
      status: json['status'] ?? 'pending',
      date: json['date'] ?? '',
      dueDate: json['dueDate'],
      description: json['description'] ?? '',
      attachment: json['attachment'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'invoiceNumber': invoiceNumber,
        'expenseNumber': expenseNumber,
        'project': project,
        'party': party,
        'amount': amount,
        'category': category,
        'status': status,
        'date': date,
        'dueDate': dueDate,
        'description': description,
        'attachment': attachment,
      };

  FinanceRecordModel copyWith({
    String? id,
    String? type,
    String? invoiceNumber,
    String? expenseNumber,
    String? project,
    String? party,
    double? amount,
    String? category,
    String? status,
    String? date,
    String? dueDate,
    String? description,
    String? attachment,
  }) {
    return FinanceRecordModel(
      id: id ?? this.id,
      type: type ?? this.type,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      expenseNumber: expenseNumber ?? this.expenseNumber,
      project: project ?? this.project,
      party: party ?? this.party,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      status: status ?? this.status,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      description: description ?? this.description,
      attachment: attachment ?? this.attachment,
    );
  }
}

@immutable
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String time;
  final bool isRead;
  final String type; // info, warning, success

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.isRead,
    required this.type,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      time: json['time'] ?? '',
      isRead: json['isRead'] ?? false,
      type: json['type'] ?? 'info',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'time': time,
        'isRead': isRead,
        'type': type,
      };

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    String? time,
    bool? isRead,
    String? type,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      time: time ?? this.time,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
    );
  }
}
