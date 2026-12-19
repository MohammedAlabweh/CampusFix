import 'package:campusfix/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('report JSON from the API is read correctly', () {
    final r = Report.fromJson({
      'id': 1,
      'reference': 'CF-1001',
      'description': 'i can smell gas',
      'location': 'Flat 3 · Kitchen',
      'category': 'safety',
      'priority': 'emergency',
      'team': 'Accommodation Services',
      'status': 'in_progress',
      'rulesFired': ['gas smell'],
      'staffNote': null,
      'createdAt': '2026-12-20T10:00:00Z',
      'updatedAt': '2026-12-20T10:05:00Z',
      'dueBy': '2026-12-20T14:00:00Z',
    });
    expect(r.priority, Priority.emergency);
    expect(r.status, ReportStatus.inProgress);
    expect(r.dueBy.difference(r.createdAt), const Duration(hours: 4));
  });

  test('check result for no repair has no priority', () {
    final c = CheckResult.fromJson({
      'noRepairNeeded': true,
      'category': 'no_repair_needed',
      'priority': null,
      'team': 'Help assistant',
      'rulesFired': <String>[],
      'needsReview': false,
      'aiAvailable': true,
      'helpMessage': 'No repair needed',
    });
    expect(c.priority, isNull);
    expect(c.noRepairNeeded, isTrue);
  });

  test('labels are readable', () {
    expect(categoryLabel('it_av'), 'IT / AV');
    expect(Priority.urgent.target, 'Someone will attend within 8 hours');
  });
}
