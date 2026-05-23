import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

class HiveService {
  static const String settingsBoxName = 'app_settings';
  static const String usersBoxName = 'users';
  static const String projectsBoxName = 'projects';
  static const String crmBoxName = 'crm_leads';
  static const String inventoryBoxName = 'inventory';
  static const String financeBoxName = 'finance';
  static const String notificationsBoxName = 'notifications';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Open all boxes
    await Hive.openBox(settingsBoxName);
    await Hive.openBox(usersBoxName);
    await Hive.openBox(projectsBoxName);
    await Hive.openBox(crmBoxName);
    await Hive.openBox(inventoryBoxName);
    await Hive.openBox(financeBoxName);
    await Hive.openBox(notificationsBoxName);

    // Seed database if empty
    await _seedIfNeeded();
  }

  static Future<void> _seedIfNeeded() async {
    final settingsBox = Hive.box(settingsBoxName);
    final usersBox = Hive.box(usersBoxName);
    final projectsBox = Hive.box(projectsBoxName);
    final crmBox = Hive.box(crmBoxName);
    final inventoryBox = Hive.box(inventoryBoxName);
    final financeBox = Hive.box(financeBoxName);
    final notificationsBox = Hive.box(notificationsBoxName);

    // 1. Seed App Settings (Theme, Session, Onboarding)
    if (settingsBox.isEmpty) {
      await settingsBox.put('themeMode', 'dark'); // default theme mode
      await settingsBox.put('hasSeenOnboarding', false);
      await settingsBox.put('currentUserEmail', null);
    }

    // 2. Seed Default User (Admin credentials)
    if (usersBox.isEmpty || !usersBox.containsKey('manager@sizaconstruction.com')) {
      final userId = Uuid().v4();
      await usersBox.put('manager@sizaconstruction.com', {
        'id': userId,
        'name': 'Surya Poudel',
        'email': 'manager@sizaconstruction.com',
        'password': 'password123', // Demo password
        'role': 'Project Manager',
        'avatar': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
        'createdAt': DateTime.now().toIso8601String(),
      });
    }

    // 3. Seed Projects & Tasks
    if (projectsBox.isEmpty) {
      final p1Id = 'p1_greenvalley';
      final p2Id = 'p2_businessplaza';
      final p3Id = 'p3_highwaybypass';

      await projectsBox.put(p1Id, {
        'id': p1Id,
        'name': 'Greenvalley Residential Heights',
        'description': 'Construction of a premium 12-story green residential building in Pokhara. Focuses on eco-friendly concrete, rainwater harvesting, solar roofing, and luxury duplexes.',
        'budget': 850000.0,
        'spent': 520000.0,
        'progress': 0.61,
        'status': 'active', // active, completed, delayed, planning
        'startDate': '2026-01-10',
        'endDate': '2026-12-15',
        'team': [
          {'name': 'Surya Poudel', 'role': 'Project Manager', 'avatar': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=100'},
          {'name': 'Anil Sharma', 'role': 'Site Engineer', 'avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=100'},
          {'name': 'Sarita Shrestha', 'role': 'Lead Architect', 'avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100'},
        ],
        'tasks': [
          {'id': 't1_1', 'title': 'Clear site and excavate foundation', 'status': 'completed', 'priority': 'high', 'assignedTo': 'Anil Sharma', 'dueDate': '2026-02-15'},
          {'id': 't1_2', 'title': 'Pour concrete raft foundation', 'status': 'completed', 'priority': 'high', 'assignedTo': 'Anil Sharma', 'dueDate': '2026-03-20'},
          {'id': 't1_3', 'title': 'Erect structural pillars - Floors 1-4', 'status': 'completed', 'priority': 'high', 'assignedTo': 'Anil Sharma', 'dueDate': '2026-04-30'},
          {'id': 't1_4', 'title': 'Bricklaying & partition walls - Floor 1-3', 'status': 'in_progress', 'priority': 'medium', 'assignedTo': 'Anil Sharma', 'dueDate': '2026-06-10'},
          {'id': 't1_5', 'title': 'Electrical & plumbing rough-ins', 'status': 'todo', 'priority': 'medium', 'assignedTo': 'Surya Poudel', 'dueDate': '2026-07-15'},
          {'id': 't1_6', 'title': 'Interior plastering & priming', 'status': 'todo', 'priority': 'low', 'assignedTo': 'Sarita Shrestha', 'dueDate': '2026-08-30'},
        ],
        'milestones': [
          {'id': 'm1_1', 'title': 'Substructure & Foundation', 'isCompleted': true, 'targetDate': '2026-03-25'},
          {'id': 'm1_2', 'title': 'Superstructure (Floors 1-6)', 'isCompleted': false, 'targetDate': '2026-06-30'},
          {'id': 'm1_3', 'title': 'Finishing & Interior Fitouts', 'isCompleted': false, 'targetDate': '2026-11-15'},
        ],
        'risks': [
          {'id': 'r1_1', 'title': 'Monsoon weather delay', 'severity': 'medium', 'status': 'mitigated', 'mitigation': 'Pre-scheduled outdoor heavy lifting before monsoon onset.'},
          {'id': 'r1_2', 'title': 'Cement price volatility', 'severity': 'high', 'status': 'active', 'mitigation': 'Secured bulk purchase agreement lock-in rate with UltraTech.'},
        ],
        'costEstimates': [
          {'category': 'Materials', 'estimated': 400000.0, 'actual': 260000.0},
          {'category': 'Labor & Subcontractors', 'estimated': 300000.0, 'actual': 190000.0},
          {'category': 'Equipment Rental', 'estimated': 100000.0, 'actual': 50000.0},
          {'category': 'Permits & Consulting', 'estimated': 50000.0, 'actual': 20000.0},
        ],
        'activities': [
          {'time': '2026-05-22T14:30:00', 'userName': 'Anil Sharma', 'message': 'Completed task "Erect structural pillars - Floors 1-4"'},
          {'time': '2026-05-21T09:15:00', 'userName': 'Sarita Shrestha', 'message': 'Uploaded layout revisions version 2.4 to attachments'},
          {'time': '2026-05-18T16:00:00', 'userName': 'Surya Poudel', 'message': 'Approved bulk payment of Rs. 45,000 for Steel TMT Bars'},
        ],
        'attachments': [
          {'name': 'Greenvalley_Site_Plan.pdf', 'size': '4.2 MB', 'uploadedBy': 'Sarita Shrestha'},
          {'name': 'Foundation_Specs_Approved.pdf', 'size': '1.8 MB', 'uploadedBy': 'Anil Sharma'},
        ]
      });

      await projectsBox.put(p2Id, {
        'id': p2Id,
        'name': 'Central Business Plaza',
        'description': 'A high-rise commercial complex tailored for tech startups and luxury retail outlets. Features glass facade architecture, underground multi-level parking, smart building automation, and high-speed fiber channels.',
        'budget': 2400000.0,
        'spent': 1980000.0,
        'progress': 0.825,
        'status': 'active',
        'startDate': '2025-03-15',
        'endDate': '2026-08-30',
        'team': [
          {'name': 'Surya Poudel', 'role': 'Project Manager', 'avatar': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=100'},
          {'name': 'Kshitiz Thapa', 'role': 'Site Supervisor', 'avatar': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100'},
          {'name': 'Sarita Shrestha', 'role': 'Lead Architect', 'avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100'},
        ],
        'tasks': [
          {'id': 't2_1', 'title': 'Reinforced concrete shell construction', 'status': 'completed', 'priority': 'high', 'assignedTo': 'Kshitiz Thapa', 'dueDate': '2025-11-20'},
          {'id': 't2_2', 'title': 'Glass curtain wall installation', 'status': 'completed', 'priority': 'high', 'assignedTo': 'Sarita Shrestha', 'dueDate': '2026-02-15'},
          {'id': 't2_3', 'title': 'HVAC ducting & central units', 'status': 'completed', 'priority': 'high', 'assignedTo': 'Kshitiz Thapa', 'dueDate': '2026-04-10'},
          {'id': 't2_4', 'title': 'Elevator shafts and machinery setup', 'status': 'in_progress', 'priority': 'high', 'assignedTo': 'Kshitiz Thapa', 'dueDate': '2026-06-15'},
          {'id': 't2_5', 'title': 'Drywall partition & fire sealing', 'status': 'in_progress', 'priority': 'medium', 'assignedTo': 'Sarita Shrestha', 'dueDate': '2026-07-01'},
          {'id': 't2_6', 'title': 'Lobby granite work & painting', 'status': 'todo', 'priority': 'medium', 'assignedTo': 'Kshitiz Thapa', 'dueDate': '2026-08-10'},
        ],
        'milestones': [
          {'id': 'm2_1', 'title': 'Building Envelope (Glass Shell)', 'isCompleted': true, 'targetDate': '2026-02-28'},
          {'id': 'm2_2', 'title': 'MEP Infrastructure Integration', 'isCompleted': true, 'targetDate': '2026-04-20'},
          {'id': 'm2_3', 'title': 'Interior Fitouts & Tenant Handover', 'isCompleted': false, 'targetDate': '2026-08-30'},
        ],
        'risks': [
          {'id': 'r2_1', 'title': 'Import customs delay on glass facade', 'severity': 'high', 'status': 'mitigated', 'mitigation': 'Pre-ordered 4 months in advance, routed via VIP dry-port.'},
        ],
        'costEstimates': [
          {'category': 'Materials', 'estimated': 1200000.0, 'actual': 1050000.0},
          {'category': 'Labor & Subcontractors', 'estimated': 800000.0, 'actual': 680000.0},
          {'category': 'Equipment Rental', 'estimated': 250000.0, 'actual': 200000.0},
          {'category': 'Permits & Consulting', 'estimated': 150000.0, 'actual': 50000.0},
        ],
        'activities': [
          {'time': '2026-05-23T08:15:00', 'userName': 'Kshitiz Thapa', 'message': 'Elevator cabin alignment is underway in shaft 2.'},
          {'time': '2026-05-20T11:40:00', 'userName': 'Surya Poudel', 'message': 'Submitted fire clearance compliance check report.'},
        ],
        'attachments': [
          {'name': 'HVAC_Schedules_Final.pdf', 'size': '8.6 MB', 'uploadedBy': 'Kshitiz Thapa'},
          {'name': 'Glass_Facade_Structural_Calcs.pdf', 'size': '5.4 MB', 'uploadedBy': 'Sarita Shrestha'},
        ]
      });

      await projectsBox.put(p3Id, {
        'id': p3Id,
        'name': 'Highway Bypass Sect A',
        'description': 'Four-lane highway bypass expansion (Sector A) connecting major dry ports. Involves massive earthwork excavation, reinforcement of embankment retainers, culvert construction, and standard safety asphalt laying.',
        'budget': 5000000.0,
        'spent': 1200000.0,
        'progress': 0.24,
        'status': 'planning',
        'startDate': '2026-04-01',
        'endDate': '2027-09-30',
        'team': [
          {'name': 'Surya Poudel', 'role': 'Project Manager', 'avatar': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=100'},
          {'name': 'Anil Sharma', 'role': 'Site Engineer', 'avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=100'},
        ],
        'tasks': [
          {'id': 't3_1', 'title': 'Surveying & geotech core sampling', 'status': 'completed', 'priority': 'high', 'assignedTo': 'Anil Sharma', 'dueDate': '2026-04-20'},
          {'id': 't3_2', 'title': 'Right-of-way clearing & tree moving', 'status': 'completed', 'priority': 'high', 'assignedTo': 'Anil Sharma', 'dueDate': '2026-05-15'},
          {'id': 't3_3', 'title': 'Sub-grade embankment earth filling', 'status': 'in_progress', 'priority': 'high', 'assignedTo': 'Anil Sharma', 'dueDate': '2026-08-30'},
          {'id': 't3_4', 'title': 'Precast drainage culverts placement', 'status': 'todo', 'priority': 'medium', 'assignedTo': 'Anil Sharma', 'dueDate': '2026-11-15'},
          {'id': 't3_5', 'title': 'Granular sub-base pavement base layer', 'status': 'todo', 'priority': 'medium', 'assignedTo': 'Anil Sharma', 'dueDate': '2027-02-15'},
          {'id': 't3_6', 'title': 'Asphalt laying & crash barriers', 'status': 'todo', 'priority': 'high', 'assignedTo': 'Surya Poudel', 'dueDate': '2027-08-30'},
        ],
        'milestones': [
          {'id': 'm3_1', 'title': 'Clearing & Geotech Validation', 'isCompleted': true, 'targetDate': '2026-04-30'},
          {'id': 'm3_2', 'title': 'Earthwork & Drainage Completion', 'isCompleted': false, 'targetDate': '2026-12-15'},
          {'id': 'm3_3', 'title': 'Asphalt laying & Road Markings', 'isCompleted': false, 'targetDate': '2027-09-01'},
        ],
        'risks': [
          {'id': 'r3_1', 'title': 'Land acquisition legal disputes', 'severity': 'high', 'status': 'active', 'mitigation': 'Engaged local municipal ombudsman to resolve boundary claims early.'},
        ],
        'costEstimates': [
          {'category': 'Earthwork & Excavation', 'estimated': 1500000.0, 'actual': 800000.0},
          {'category': 'Sub-grade Materials', 'estimated': 1500000.0, 'actual': 250000.0},
          {'category': 'Pavement & Asphalt', 'estimated': 1200000.0, 'actual': 0.0},
          {'category': 'Drainage & Bridges', 'estimated': 800000.0, 'actual': 150000.0},
        ],
        'activities': [
          {'time': '2026-05-23T06:00:00', 'userName': 'Anil Sharma', 'message': 'Heavy grading machinery mobilized to sector A bypass marker.'},
        ],
        'attachments': [
          {'name': 'SectA_RightOfWay_Drawings.pdf', 'size': '12.4 MB', 'uploadedBy': 'Anil Sharma'},
        ]
      });
    }

    // 4. Seed CRM Leads
    if (crmBox.isEmpty) {
      await crmBox.put('lead1', {
        'id': 'lead1',
        'company': 'Elite Developers Group',
        'value': 150000.0,
        'status': 'proposal_sent', // new, qualified, proposal_sent, negotiation, won, lost
        'contactName': 'Anil Sharma',
        'email': 'a.sharma@elitedevelopers.com',
        'phone': '+977-9851012345',
        'source': 'Referral',
        'notes': 'Anil is interested in executing a steel framework warehouse project. Sent standard rate quotation. Expecting review by Tuesday.',
        'nextFollowUp': '2026-05-26T10:00:00',
        'timeline': [
          {'time': '2026-05-22T10:30:00', 'type': 'call', 'title': 'Requirement gathering phone call', 'desc': 'Discussed warehouse specs (height, span width, loading bay numbers).'},
          {'time': '2026-05-23T15:00:00', 'type': 'email', 'title': 'Emailed rate proposal v1', 'desc': 'Sent estimation matrix for cement and high-grade TMT structural components.'},
        ]
      });

      await crmBox.put('lead2', {
        'id': 'lead2',
        'company': 'Kathmandu Heritage Hotel',
        'value': 420000.0,
        'status': 'negotiation',
        'contactName': 'Sarita Shrestha',
        'email': 'sarita@heritagehotel.com.np',
        'phone': '+977-1-4433221',
        'source': 'Website Inquiry',
        'notes': 'Renovation of historic boutique wing. High requirement on local bricks, wood crafts, and seismic retrofitting. Currently negotiating architectural consulting rates.',
        'nextFollowUp': '2026-05-25T14:00:00',
        'timeline': [
          {'time': '2026-05-20T12:00:00', 'type': 'meeting', 'title': 'In-office architectural scoping', 'desc': 'Reviewed preservation guidelines and retrofitting blueprints.'},
          {'time': '2026-05-22T16:30:00', 'type': 'document', 'title': 'Received client counter-offer', 'desc': 'Sarita requested a 8% discount on structural engineering fee.'},
        ]
      });

      await crmBox.put('lead3', {
        'id': 'lead3',
        'company': 'Modern Eco Villa Project',
        'value': 85000.0,
        'status': 'qualified',
        'contactName': 'Dipendra Giri',
        'email': 'dgiri@ecoliving.org',
        'phone': '+977-9803124578',
        'source': 'Social Media',
        'notes': 'Wants a passive solar residency setup in Pokhara hillock. Has land clearance sorted. Qualified based on budget match.',
        'nextFollowUp': '2026-05-29T11:00:00',
        'timeline': [
          {'time': '2026-05-23T11:00:00', 'type': 'call', 'title': 'Initial pre-qualification check', 'desc': 'Verified land papers, structural requirements, and budget threshold.'},
        ]
      });

      await crmBox.put('lead4', {
        'id': 'lead4',
        'company': 'Metro Transit Depot',
        'value': 1200000.0,
        'status': 'lost',
        'contactName': 'Er. Ramesh Pokhrel',
        'email': 'ramesh@metrotransit.gov.np',
        'phone': '+977-1-5509988',
        'source': 'Public Tender',
        'notes': 'Government terminal expansion bidding. Lost because our bid estimation was 12% higher than low-cost bidders. Need to optimize subcontractor raw material costs next time.',
        'nextFollowUp': null,
        'timeline': [
          {'time': '2026-04-15T09:00:00', 'type': 'document', 'title': 'Submitted formal tender proposal', 'desc': 'Sent custom bid bundle via registered post.'},
          {'time': '2026-05-18T10:00:00', 'type': 'notification', 'title': 'Tender opening results published', 'desc': 'Ranked 3rd in financial bids. Tender awarded to competitor.'},
        ]
      });

      await crmBox.put('lead5', {
        'id': 'lead5',
        'company': 'Smart City Apartments',
        'value': 750000.0,
        'status': 'won',
        'contactName': 'Manoj Adhikari',
        'email': 'manoj@smartcitynepal.com',
        'phone': '+977-9841223344',
        'source': 'Cold Outreach',
        'notes': 'Commercial structural consultancy and site grading supervision contract signed. Initial advance received. Project initialized in system database.',
        'nextFollowUp': null,
        'timeline': [
          {'time': '2026-05-10T14:00:00', 'type': 'meeting', 'title': 'Contract sign-off', 'desc': 'Signed service Level agreement at Smart City head office.'},
          {'time': '2026-05-15T10:00:00', 'type': 'finance', 'title': 'Advance invoice paid', 'desc': 'Manoj processed the 15% upfront consulting retainer fee (Rs. 112,500).'},
        ]
      });
    }

    // 5. Seed Inventory Items
    if (inventoryBox.isEmpty) {
      await inventoryBox.put('inv1', {
        'id': 'inv1',
        'name': 'Cement OPC (UltraTech)',
        'category': 'Aggregates & Binding',
        'stock': 1200,
        'minStock': 200,
        'unit': 'bags',
        'warehouse': 'Site A Storehouse',
        'lastUpdated': '2026-05-23T08:00:00',
        'history': [
          {'time': '2026-05-22T08:00:00', 'type': 'in', 'quantity': 500, 'reference': 'Procurement Order PO-102'},
          {'time': '2026-05-23T08:00:00', 'type': 'out', 'quantity': 150, 'reference': 'Site A block laying dispatch'},
        ]
      });

      await inventoryBox.put('inv2', {
        'id': 'inv2',
        'name': 'TMT Steel Bars (12mm)',
        'category': 'Metal Works',
        'stock': 45.0,
        'minStock': 10.0,
        'unit': 'tons',
        'warehouse': 'Central Logistics Yard',
        'lastUpdated': '2026-05-21T11:30:00',
        'history': [
          {'time': '2026-05-18T10:00:00', 'type': 'in', 'quantity': 25.0, 'reference': 'PO-98 Jagdamba Steel'},
          {'time': '2026-05-21T11:30:00', 'type': 'out', 'quantity': 5.0, 'reference': 'Greenvalley pillar reinforcement'},
        ]
      });

      await inventoryBox.put('inv3', {
        'id': 'inv3',
        'name': 'Sand (Fine Grading)',
        'category': 'Aggregates & Binding',
        'stock': 80.0, // Alert: less than minStock (100)
        'minStock': 100.0,
        'unit': 'cu.m',
        'warehouse': 'Site A Storehouse',
        'lastUpdated': '2026-05-23T07:15:00',
        'history': [
          {'time': '2026-05-23T07:15:00', 'type': 'out', 'quantity': 35.0, 'reference': 'Lobby screed work dispatch'},
        ]
      });

      await inventoryBox.put('inv4', {
        'id': 'inv4',
        'name': 'Bricks (Red Clay)',
        'category': 'Masonry',
        'stock': 25000,
        'minStock': 5000,
        'unit': 'pcs',
        'warehouse': 'Site B Dump',
        'lastUpdated': '2026-05-22T15:00:00',
        'history': [
          {'time': '2026-05-22T15:00:00', 'type': 'in', 'quantity': 10000, 'reference': 'PO-104 Local Brick Kiln'},
        ]
      });

      await inventoryBox.put('inv5', {
        'id': 'inv5',
        'name': 'Electrical Cable Roll (2.5mm)',
        'category': 'Electrical & Cabling',
        'stock': 5, // Alert: less than minStock (15)
        'minStock': 15,
        'unit': 'rolls',
        'warehouse': 'Central Logistics Yard',
        'lastUpdated': '2026-05-20T09:00:00',
        'history': [
          {'time': '2026-05-20T09:00:00', 'type': 'out', 'quantity': 10, 'reference': 'Central Plaza rough wiring'},
        ]
      });
    }

    // 6. Seed Finance & Accounting Records
    if (financeBox.isEmpty) {
      // Invoices
      await financeBox.put('inv_101', {
        'id': 'inv_101',
        'type': 'invoice',
        'invoiceNumber': 'INV-2026-001',
        'project': 'Greenvalley Residential Heights',
        'party': 'Anil Sharma (Site Rep)',
        'amount': 112500.0,
        'category': 'Consultancy Retainer',
        'status': 'paid', // draft, pending, approved, paid, void
        'date': '2026-05-15',
        'dueDate': '2026-05-30',
        'description': 'Consultancy fees retainer for structural safety certificate validation.',
        'attachment': 'receipt_consultancy.png',
      });

      await financeBox.put('inv_102', {
        'id': 'inv_102',
        'type': 'invoice',
        'invoiceNumber': 'INV-2026-002',
        'project': 'Central Business Plaza',
        'party': 'City Developers Corp',
        'amount': 45000.0,
        'category': 'Milestone Payment',
        'status': 'pending',
        'date': '2026-05-20',
        'dueDate': '2026-06-20',
        'description': 'Progressive billing invoice for glass wall completion approval.',
        'attachment': 'receipt_facade.png',
      });

      // Expenses
      await financeBox.put('exp_201', {
        'id': 'exp_201',
        'type': 'expense',
        'expenseNumber': 'EXP-2026-054',
        'project': 'Greenvalley Residential Heights',
        'party': 'UltraTech Cement Distributors',
        'amount': 7200.0,
        'category': 'Materials',
        'status': 'approved', // pending, approved, rejected
        'date': '2026-05-22',
        'description': 'Purchase of 900 bags of OPC high-strength structural grade cement.',
        'attachment': 'invoice_ultratech_cement.pdf',
      });

      await financeBox.put('exp_202', {
        'id': 'exp_202',
        'type': 'expense',
        'expenseNumber': 'EXP-2026-055',
        'project': 'Central Business Plaza',
        'party': 'Himalayan Cranes Rental',
        'amount': 12000.0,
        'category': 'Equipment Rental',
        'status': 'pending',
        'date': '2026-05-23',
        'description': 'Weekly rental fee for 45-ton tower crane at central site.',
        'attachment': null,
      });

      await financeBox.put('exp_203', {
        'id': 'exp_203',
        'type': 'expense',
        'expenseNumber': 'EXP-2026-056',
        'project': 'Greenvalley Residential Heights',
        'party': 'Labor Subcontractor Union',
        'amount': 15600.0,
        'category': 'Labor',
        'status': 'approved',
        'date': '2026-05-18',
        'description': 'Weekly wage payout for concrete pouring labor crews.',
        'attachment': 'labor_timesheets_wk20.pdf',
      });
    }

    // 7. Seed Notifications
    if (notificationsBox.isEmpty) {
      await notificationsBox.put('notif1', {
        'id': 'notif1',
        'title': 'Low Stock Alert: Sand (Fine)',
        'message': 'Warehouse Site A has only 80 cu.m left. Minimum stock threshold is 100 cu.m. Please initiate procurement.',
        'time': '2026-05-23T07:15:00',
        'isRead': false,
        'type': 'warning', // info, warning, success
      });

      await notificationsBox.put('notif2', {
        'id': 'notif2',
        'title': 'Project Update: Central Business Plaza',
        'message': 'Kshitiz Thapa completed task "Glass curtain wall installation" successfully.',
        'time': '2026-05-23T08:15:00',
        'isRead': false,
        'type': 'success',
      });

      await notificationsBox.put('notif3', {
        'id': 'notif3',
        'title': 'New Pending Expense Invoice',
        'message': 'Weekly rental fee invoice of Rs. 12,000 for Himalayan Cranes is pending review.',
        'time': '2026-05-23T09:30:00',
        'isRead': true,
        'type': 'info',
      });
    }
  }
}
