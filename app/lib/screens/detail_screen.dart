import 'dart:async';

import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';
import '../widgets/glass.dart';

/// Tracks one report. Refreshes every few seconds so staff updates appear live.
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.reportId});
  final int reportId;
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Report? _report;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final r = await api.report(widget.reportId);
      if (!mounted) return;
      setState(() {
        _report = r;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  String _time(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final r = _report;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, title: Text(r?.reference ?? 'Report'), centerTitle: true),
      body: GlassBackground(
        warning: r?.priority == Priority.emergency && r?.status != ReportStatus.fixed,
        child: SafeArea(
          child: r == null
              ? Center(child: _error != null ? Text(_error!) : const CircularProgressIndicator())
              : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                  Text(r.description, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.2)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    PriorityChip(r.priority),
                    Chip(label: Text(r.location), shape: const StadiumBorder(), visualDensity: VisualDensity.compact),
                  ]),
                  const SizedBox(height: 16),
                  GlassCard(child: _Timeline(report: r, time: _time)),
                  if (r.staffNote != null) ...[
                    const SizedBox(height: 14),
                    GlassCard(
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Icon(Icons.chat_bubble_outline, color: CF.tint),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Message from ${r.team}', style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(r.staffNote!),
                          ]),
                        ),
                      ]),
                    ),
                  ],
                  const SizedBox(height: 14),
                  GlassCard(
                    child: Text(
                      r.status == ReportStatus.fixed
                          ? 'This report is closed.'
                          : 'Target: ${r.priority.target.toLowerCase()} (by ${_time(r.dueBy)}${r.dueBy.day != DateTime.now().day ? ' on ${r.dueBy.day}/${r.dueBy.month}' : ''}).',
                      style: const TextStyle(color: CF.muted),
                    ),
                  ),
                ]),
        ),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.report, required this.time});
  final Report report;
  final String Function(DateTime) time;

  @override
  Widget build(BuildContext context) {
    final steps = [
      ('Report sent', time(report.createdAt)),
      ('Checked: ${report.priority.label.toLowerCase()}, ${categoryLabel(report.category).toLowerCase()}', 'CampusFix AI'),
      ('Assigned to ${report.team}', ''),
      ('In progress', ''),
      ('Fixed', ''),
    ];
    // How many steps are done, from the report's status.
    final done = switch (report.status) {
      ReportStatus.newReport => 2,
      ReportStatus.assigned => 3,
      ReportStatus.inProgress => 4,
      ReportStatus.fixed => 5,
    };
    return Column(children: [
      for (var i = 0; i < steps.length; i++)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Column(children: [
            Icon(i < done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: i < done ? CF.tint : CF.muted.withValues(alpha: 0.5), size: 24),
            if (i < steps.length - 1)
              Container(width: 2, height: 26, color: i < done - 1 ? CF.tint : CF.muted.withValues(alpha: 0.25)),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(steps[i].$1,
                    style: TextStyle(fontSize: 16, fontWeight: i < done ? FontWeight.w600 : FontWeight.w400,
                        color: i < done ? CF.ink : CF.muted)),
                if (steps[i].$2.isNotEmpty && i < done)
                  Text(steps[i].$2, style: const TextStyle(fontSize: 13, color: CF.muted)),
              ]),
            ),
          ),
        ]),
    ]);
  }
}
