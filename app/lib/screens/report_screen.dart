import 'package:flutter/material.dart';

import '../api.dart';
import '../config.dart';
import '../widgets/glass.dart';
import 'result_screen.dart';

/// The student describes the fault in their own words.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.area});
  final String area; // 'halls' or 'campus'
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const rooms = ['Kitchen', 'Bathroom', 'Bedroom', 'Hallway'];
  final _description = TextEditingController();
  final _campusPlace = TextEditingController();
  String _room = rooms.first;
  bool _checking = false;
  String? _error;

  bool get _halls => widget.area == 'halls';
  String get _location => _halls ? '${DemoStudent.flat} · $_room' : _campusPlace.text.trim();

  @override
  void dispose() {
    _description.dispose();
    _campusPlace.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final text = _description.text.trim();
    if (text.length < 3) {
      setState(() => _error = 'Describe the problem in a few words.');
      return;
    }
    if (_location.isEmpty) {
      setState(() => _error = 'Say which building and room.');
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final result = await api.check(text, widget.area, _location);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ResultScreen(description: text, area: widget.area, location: _location, result: result),
      ));
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('New report'), centerTitle: true),
      body: GlassBackground(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            const LargeTitle("What's the problem?"),
            const SizedBox(height: 14),
            if (_halls)
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final room in rooms)
                  ChoiceChip(
                    label: Text(room),
                    selected: _room == room,
                    onSelected: (_) => setState(() => _room = room),
                    shape: const StadiumBorder(),
                  ),
              ])
            else
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: TextField(
                  controller: _campusPlace,
                  decoration: const InputDecoration(border: InputBorder.none, labelText: 'Building and room', hintText: 'e.g. 2Q · Room 2Q50'),
                ),
              ),
            const SizedBox(height: 16),
            GlassCard(
              child: TextField(
                controller: _description,
                maxLines: 5,
                maxLength: 1000,
                style: const TextStyle(fontSize: 18, height: 1.4),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  labelText: 'In your own words',
                  hintText: "e.g. the oven won't turn on",
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(8, 10, 8, 0),
              child: Text('No need to pick a category. CampusFix works it out.', style: TextStyle(color: CF.muted, fontSize: 13)),
            ),
            if (_error != null)
              Padding(padding: const EdgeInsets.all(8), child: Text(_error!, style: const TextStyle(color: CF.red))),
            const SizedBox(height: 24),
            PillButton(label: 'Check my report', loading: _checking, onPressed: _check),
          ]),
        ),
      ),
    );
  }
}
