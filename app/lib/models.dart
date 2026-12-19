// Mirrors docs/api-contract.md.

enum Priority { emergency, urgent, routine }

enum ReportStatus { newReport, assigned, inProgress, fixed }

Priority? priorityFrom(String? s) => switch (s) {
      'emergency' => Priority.emergency,
      'urgent' => Priority.urgent,
      'routine' => Priority.routine,
      _ => null,
    };

ReportStatus statusFrom(String s) => switch (s) {
      'assigned' => ReportStatus.assigned,
      'in_progress' => ReportStatus.inProgress,
      'fixed' => ReportStatus.fixed,
      _ => ReportStatus.newReport,
    };

extension PriorityText on Priority {
  String get label => switch (this) {
        Priority.emergency => 'Emergency',
        Priority.urgent => 'Urgent',
        Priority.routine => 'Routine',
      };

  /// UWE repairs service standards.
  String get target => switch (this) {
        Priority.emergency => 'Someone will attend within 4 hours',
        Priority.urgent => 'Someone will attend within 8 hours',
        Priority.routine => 'Fixed within 7 days',
      };
}

extension StatusText on ReportStatus {
  String get label => switch (this) {
        ReportStatus.newReport => 'Sent',
        ReportStatus.assigned => 'Assigned',
        ReportStatus.inProgress => 'In progress',
        ReportStatus.fixed => 'Fixed',
      };
}

String categoryLabel(String c) => const {
      'plumbing_water': 'Plumbing / water',
      'heating_hot_water': 'Heating / hot water',
      'electrical_lighting': 'Electrical / lighting',
      'kitchen_appliances': 'Kitchen appliance',
      'doors_windows_locks': 'Doors, windows, locks',
      'furniture_fittings': 'Furniture / fittings',
      'it_av': 'IT / AV',
      'cleaning_pests': 'Cleaning / pests',
      'safety': 'Safety',
      'no_repair_needed': 'No repair needed',
      'unclassified': 'Not classified yet',
    }[c] ??
    c.replaceAll('_', ' ');

/// What the AI thinks, before the student presses Send.
class CheckResult {
  CheckResult({
    required this.noRepairNeeded,
    required this.category,
    required this.priority,
    required this.team,
    required this.rulesFired,
    required this.needsReview,
    required this.aiAvailable,
    this.helpMessage,
  });

  final bool noRepairNeeded;
  final String category;
  final Priority? priority;
  final String team;
  final List<String> rulesFired;
  final bool needsReview;
  final bool aiAvailable;
  final String? helpMessage;

  factory CheckResult.fromJson(Map<String, dynamic> j) => CheckResult(
        noRepairNeeded: j['noRepairNeeded'] as bool,
        category: j['category'] as String,
        priority: priorityFrom(j['priority'] as String?),
        team: j['team'] as String,
        rulesFired: List<String>.from(j['rulesFired'] as List),
        needsReview: j['needsReview'] as bool,
        aiAvailable: j['aiAvailable'] as bool,
        helpMessage: j['helpMessage'] as String?,
      );
}

class Report {
  Report({
    required this.id,
    required this.reference,
    required this.description,
    required this.location,
    required this.category,
    required this.priority,
    required this.team,
    required this.status,
    required this.rulesFired,
    required this.staffNote,
    required this.createdAt,
    required this.updatedAt,
    required this.dueBy,
  });

  final int id;
  final String reference;
  final String description;
  final String location;
  final String category;
  final Priority priority;
  final String team;
  final ReportStatus status;
  final List<String> rulesFired;
  final String? staffNote;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime dueBy;

  factory Report.fromJson(Map<String, dynamic> j) => Report(
        id: j['id'] as int,
        reference: j['reference'] as String,
        description: j['description'] as String,
        location: j['location'] as String,
        category: j['category'] as String,
        priority: priorityFrom(j['priority'] as String) ?? Priority.routine,
        team: j['team'] as String,
        status: statusFrom(j['status'] as String),
        rulesFired: List<String>.from(j['rulesFired'] as List),
        staffNote: j['staffNote'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
        updatedAt: DateTime.parse(j['updatedAt'] as String).toLocal(),
        dueBy: DateTime.parse(j['dueBy'] as String).toLocal(),
      );
}
