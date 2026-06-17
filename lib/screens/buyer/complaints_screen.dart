// lib/screens/buyer/complaints_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';

class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({super.key});
  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final _state    = AppState();
  final _subjCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _showForm = false, _submitting = false;

  @override
  void dispose() { _subjCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    final user = _state.currentUser;
    if (user == null) return;
    if (_subjCtrl.text.trim().isEmpty || _descCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please fill all fields'), backgroundColor: AppColors.warning));
      return;
    }
    setState(() => _submitting = true);
    try {
      await FirebaseFirestore.instance.collection('complaints').add({
        'fromUserId':   user.id,
        'fromUserName': user.name,
        'subject':      _subjCtrl.text.trim(),
        'description':  _descCtrl.text.trim(),
        'status':       'open',
        'adminReply':   '',
        'createdAt':    DateTime.now().toIso8601String(),
      });
      _subjCtrl.clear(); _descCtrl.clear();
      setState(() => _showForm = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Complaint submitted successfully!'),
        backgroundColor: AppColors.success));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to submit: $e'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _state.currentUser;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradHeader)),
        title: const Text('Support & Complaints'),
        actions: [
          TextButton.icon(
            icon: Icon(_showForm ? Icons.close : Icons.add,
              color: Colors.white, size: 18),
            label: Text(_showForm ? 'Cancel' : 'New',
              style: AppText.semi(13, color: Colors.white)),
            onPressed: () => setState(() => _showForm = !_showForm)),
        ],
      ),
      body: Column(children: [
        // ── New complaint form ────────────────────────────────
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          crossFadeState: _showForm
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              TextField(
                controller: _subjCtrl,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  prefixIcon: Icon(Icons.subject, color: AppColors.primary))),
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.description_outlined, color: AppColors.primary)))),
              const SizedBox(height: 14),
              GradientButton(
                label: 'Submit Complaint',
                onPressed: _submit,
                loading: _submitting),
            ]),
          ),
          secondChild: const SizedBox.shrink(),
        ),

        Expanded(
          child: StreamBuilder<List<ComplaintModel>>(
            stream: _state.myComplaintsStream(user.id),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary));
              }
              final complaints = snap.data ?? [];
              if (complaints.isEmpty) {
                return const EmptyState(
                  emoji: '🛡️', title: 'No Complaints',
                  subtitle: 'Use the + button to raise a support ticket');
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: complaints.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final c = complaints[i];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                      boxShadow: [BoxShadow(
                        color: AppColors.primary.withOpacity(0.04),
                        blurRadius: 6, offset: const Offset(0, 2))]),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.report_problem_outlined,
                          color: AppColors.warning, size: 20),
                        const SizedBox(width: 8),
                        Expanded(child: Text(c.subject, style: AppText.semi(14))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: c.status == 'open'
                                ? AppColors.warning.withOpacity(0.12)
                                : AppColors.success.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20)),
                          child: Text(
                            c.status[0].toUpperCase() + c.status.substring(1),
                            style: AppText.semi(11,
                              color: c.status == 'open' ? AppColors.warning : AppColors.success))),
                      ]),
                      const SizedBox(height: 8),
                      Text(c.description, style: AppText.body(13),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      Text(DateFormat('dd MMM yyyy').format(c.createdAt),
                        style: AppText.body(11)),
                      if (c.adminReply.isNotEmpty) ...[
                        const Divider(height: 16),
                        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('⭐', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Admin Reply',
                              style: AppText.semi(12, color: AppColors.primary)),
                            Text(c.adminReply, style: AppText.body(13)),
                          ])),
                        ]),
                      ],
                    ]),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}
