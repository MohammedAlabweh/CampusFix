import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../models.dart';
import '../widgets/glass.dart';
import 'detail_screen.dart';

/// Shows what the AI understood. Nothing is saved until the student presses Send.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.description, required this.area, required this.location, required this.result});
  final String description;
  final String area;
  final String location;
  final CheckResult result;
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _sending = false;
  String? _error;

  CheckResult get r => widget.result;
  bool get _emergency => r.priority == Priority.emergency;

  Future<void> _send({bool sendToStaff = false}) async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final report = await api.create(widget.description, widget.area, widget.location, sendToStaff: sendToStaff);
      if (!mounted) return;
      // Back to home, then open the new report so the student can track it.
      Navigator.of(context).popUntil((route) => route.isFirst);
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(reportId: report.id)));
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Review'), centerTitle: true),
      body: GlassBackground(
        warning: _emergency,
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            Text('"${widget.description}"',
                style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: CF.muted, height: 1.4)),
            const SizedBox(height: 16),
            if (r.noRepairNeeded) ..._noRepair() else if (_emergency) ..._emergencyView() else ..._normal(),
            if (_error != null)
              Padding(padding: const EdgeInsets.all(8), child: Text(_error!, style: const TextStyle(color: CF.red))),
          ]),
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          Text(label, style: const TextStyle(color: CF.muted, fontSize: 16)),
          const SizedBox(width: 12),
          Expanded(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))),
        ]),
      );

  List<Widget> _normal() {
    if (!r.aiAvailable) return _noAi();
    final p = r.priority ?? Priority.routine;
    final urgent = p == Priority.urgent;
    return [
      GlassCard(
        tint: urgent ? const Color(0x9EFFECCC) : const Color(0x99D6E7FF),
        child: Row(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: urgent ? const Color(0xFFFF9500) : const Color(0xFF007AFF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.schedule, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('PRIORITY', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
              Text(p.label, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              Text(p.target),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        child: Column(children: [
          _row('Type of fault', categoryLabel(r.category)),
          _row('Sent to', r.team),
          _row('Where', widget.location),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 24),
        child: Text(
          r.aiAvailable
              ? 'Checked by CampusFix AI. Staff review every report and can change the priority.'
              : "The AI check isn't available right now. Staff will review your report.",
          style: const TextStyle(color: CF.muted, fontSize: 13),
        ),
      ),
      PillButton(label: 'Send report', loading: _sending, onPressed: _send),
      const SizedBox(height: 10),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Something's wrong? Edit")),
    ];
  }

  List<Widget> _emergencyView() {
    const steps = [
      "Don't use switches, sockets or flames",
      'Open doors and windows',
      'Leave the flat and tell your flatmates',
      'Call the gas emergency line from outside',
    ];
    final gas = r.rulesFired.contains('gas smell');
    return [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFE8382C), Color(0xFFB42318)]),
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('EMERGENCY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 1)),
          Text(gas ? 'Possible gas leak' : 'Urgent safety risk',
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
          Text('${r.team} will attend within 4 hours once you send this.', style: const TextStyle(color: Colors.white)),
        ]),
      ),
      if (gas) ...[
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 18, 8, 8),
          child: Text('Do this now', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        ),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(children: [
            for (var i = 0; i < steps.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(radius: 13, backgroundColor: CF.red,
                    child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 13))),
                title: Text(steps[i]),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        PillButton(
          label: 'Call 0800 111 999',
          icon: Icons.call,
          colour: CF.red,
          onPressed: () => launchUrl(Uri.parse('tel:0800111999')),
        ),
      ],
      const SizedBox(height: 12),
      GlassCard(
        child: Text(
          'Why emergency? A safety rule matched "${r.rulesFired.isEmpty ? 'danger' : r.rulesFired.first}". '
          "Safety rules always win over the AI's guess.",
          style: const TextStyle(fontSize: 14),
        ),
      ),
      const SizedBox(height: 18),
      PillButton(label: 'Send emergency report', colour: CF.red, loading: _sending, onPressed: _send),
    ];
  }

  /// The AI service is down: don't guess a priority. Staff set it.
  List<Widget> _noAi() => [
        GlassCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("We couldn't check this automatically", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Send it anyway. ${r.team} will review it and set the priority within 8 hours. '
                'If anyone is in danger, call 999.', style: const TextStyle(fontSize: 16, height: 1.4)),
          ]),
        ),
        const SizedBox(height: 18),
        PillButton(label: 'Send report', loading: _sending, onPressed: _send),
      ];

  List<Widget> _noRepair() => [
        GlassCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('No repair needed', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(r.helpMessage ?? '', style: const TextStyle(fontSize: 16, height: 1.4)),
          ]),
        ),
        const SizedBox(height: 18),
        PillButton(label: 'Back to home', onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst)),
        const SizedBox(height: 10),
        // Never let the AI block a genuine fault: the student can still send it, flagged for staff.
        TextButton(
          onPressed: _sending ? null : () => _send(sendToStaff: true),
          child: const Text('Something really is broken. Send it to staff'),
        ),
      ];
}
