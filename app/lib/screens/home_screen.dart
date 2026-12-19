import 'dart:async';

import 'package:flutter/material.dart';

import '../api.dart';
import '../config.dart';
import '../models.dart';
import '../widgets/glass.dart';
import 'detail_screen.dart';
import 'report_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Report>? _reports;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // Refresh so status changes made by staff show up while the app is open.
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final reports = await api.myReports();
      if (!mounted) return;
      setState(() {
        _reports = reports;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Good morning', style: TextStyle(fontSize: 15, color: CF.muted, fontWeight: FontWeight.w500)),
                  SizedBox(height: 2),
                  LargeTitle('What needs fixing?'),
                ]),
              ),
              const SizedBox(height: 20),
              GlassCard(
                radius: 28,
                child: Column(children: [
                  Row(children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: CF.tint, borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.home_outlined, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('MY FLAT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: CF.muted, letterSpacing: 0.5)),
                        Text(DemoStudent.flat, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  PillButton(label: 'Report a fault in my flat', onPressed: () => _open(const ReportScreen(area: 'halls'))),
                ]),
              ),
              const SizedBox(height: 14),
              GlassCard(
                padding: EdgeInsets.zero,
                radius: 22,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: const Color(0xFF5856D6), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 20),
                  ),
                  title: const Text('On campus?', style: TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: const Text('Report a fault in a campus building'),
                  trailing: const Icon(Icons.chevron_right, color: CF.muted),
                  onTap: () => _open(const ReportScreen(area: 'campus')),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 24, 4, 8),
                child: Text('My reports', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              ),
              if (_error != null)
                GlassCard(child: Text(_error!, style: const TextStyle(color: CF.red)))
              else if (_reports == null)
                const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
              else if (_reports!.isEmpty)
                const GlassCard(child: Text('No reports yet. Anything you report appears here.', style: TextStyle(color: CF.muted)))
              else
                GlassCard(
                  padding: EdgeInsets.zero,
                  radius: 22,
                  child: Column(children: [
                    for (final r in _reports!)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        title: Text(r.description, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${r.status.label} · ${r.team}'),
                        trailing: PriorityChip(r.priority),
                        onTap: () => _open(DetailScreen(reportId: r.id)),
                      ),
                  ]),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
