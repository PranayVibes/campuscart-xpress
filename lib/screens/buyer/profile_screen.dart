// lib/screens/buyer/profile_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _state = AppState();
  bool _editing = false;
  final _nameCtrl    = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _collegeCtrl = TextEditingController();
  final _deptCtrl    = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = _state.currentUser;
    if (u != null) {
      _nameCtrl.text    = u.name;
      _phoneCtrl.text   = u.phone;
      _collegeCtrl.text = u.collegeName;
      _deptCtrl.text    = u.department;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose();
    _collegeCtrl.dispose(); _deptCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = _state.currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      final updated = {
        'name':        _nameCtrl.text.trim(),
        'phone':       _phoneCtrl.text.trim(),
        'collegeName': _collegeCtrl.text.trim(),
        'department':  _deptCtrl.text.trim(),
      };
      await FirebaseFirestore.instance
          .collection('users').doc(user.id).update(updated);
      user.name       = _nameCtrl.text.trim();
      user.phone      = _phoneCtrl.text.trim();
      user.collegeName = _collegeCtrl.text.trim();
      user.department = _deptCtrl.text.trim();
      _state.updateCurrentUser(user);
      setState(() => _editing = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Profile updated!'), backgroundColor: AppColors.success));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Update failed: $e'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        final user = _state.currentUser;
        if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            flexibleSpace: Container(
              decoration: const BoxDecoration(gradient: AppColors.gradHeader)),
            title: const Text('My Profile'),
            actions: [
              if (!user.isAdmin)
                TextButton(
                  onPressed: () {
                    if (_editing) { _save(); } else { setState(() => _editing = true); }
                  },
                  child: Text(_editing ? 'Save' : 'Edit',
                    style: AppText.semi(14, color: Colors.white)),
                ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(children: [
              // ── Header ───────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradHeader,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
                ),
                child: Column(children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 12),
                  Text(user.name, style: AppText.heading(20, color: Colors.white)),
                  Text(user.email, style: AppText.body(13, color: Colors.white70)),
                  if (user.collegeName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(user.collegeName, style: AppText.body(12, color: Colors.white60)),
                  ],
                  const SizedBox(height: 6),
                  Text('Joined ${DateFormat('MMM yyyy').format(user.joinedAt)}',
                    style: AppText.body(11, color: Colors.white.withOpacity(0.5))),
                ]),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // ── Edit Form ──────────────────────────────
                  if (_editing) ...[
                    Text('Edit Profile', style: AppText.semi(16)),
                    const SizedBox(height: 14),
                    TextFormField(controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline, color: AppColors.primary))),
                    const SizedBox(height: 12),
                    TextFormField(controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Phone',
                        prefixIcon: Icon(Icons.phone_outlined, color: AppColors.primary))),
                    const SizedBox(height: 12),
                    TextFormField(controller: _collegeCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'College Name',
                        prefixIcon: Icon(Icons.school_outlined, color: AppColors.primary))),
                    const SizedBox(height: 12),
                    TextFormField(controller: _deptCtrl,
                      decoration: const InputDecoration(labelText: 'Department',
                        prefixIcon: Icon(Icons.apartment_outlined, color: AppColors.primary))),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: GradientButton(
                        label: 'Save', onPressed: _save, loading: _saving)),
                      const SizedBox(width: 12),
                      Expanded(child: OutlinedButton(
                        onPressed: () => setState(() => _editing = false),
                        child: const Text('Cancel'))),
                    ]),
                    const SizedBox(height: 24),
                  ],

                  // ── Info Cards ────────────────────────────
                  if (!_editing) ...[
                    Text('Account Information', style: AppText.semi(16)),
                    const SizedBox(height: 14),
                    _InfoCard(icon: Icons.phone_outlined, label: 'Phone',
                      value: user.phone.isNotEmpty ? user.phone : 'Not set'),
                    _InfoCard(icon: Icons.school_outlined, label: 'College',
                      value: user.collegeName.isNotEmpty ? user.collegeName : 'Not set'),
                    _InfoCard(icon: Icons.apartment_outlined, label: 'Department',
                      value: user.department.isNotEmpty ? user.department : 'Not set'),
                    const SizedBox(height: 20),
                  ],

                  // ── Stats ─────────────────────────────────
                  Text('Activity', style: AppText.semi(16)),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: StatCard(
                      title: 'Total Orders', value: '${user.totalOrders}',
                      emoji: '📦', color: AppColors.primary)),
                    const SizedBox(width: 14),
                    Expanded(child: StatCard(
                      title: 'Listings', value: '${user.totalListings}',
                      emoji: '🏪', color: AppColors.primaryMid)),
                  ]),
                  const SizedBox(height: 20),

                  // ── My Listings ───────────────────────────
                  Text('My Listings', style: AppText.semi(16)),
                  const SizedBox(height: 12),
                  StreamBuilder<List<ProductModel>>(
                    stream: AppState().myListingsStream(user.id),
                    builder: (ctx, snap) {
                      final items = snap.data ?? [];
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: AppColors.primary));
                      }
                      if (items.isEmpty) {
                        return const EmptyState(
                          emoji: '📭', title: 'No Listings',
                          subtitle: 'List your first item!');
                      }
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _ListingTile(product: items[i]),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.divider)),
    child: Row(children: [
      Icon(icon, color: AppColors.primary, size: 20),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppText.body(11)),
        Text(value, style: AppText.semi(14)),
      ]),
    ]),
  );
}

class _ListingTile extends StatelessWidget {
  final ProductModel product;
  const _ListingTile({required this.product});

  Color get _statusColor => switch (product.status) {
    'approved' => AppColors.success,
    'rejected' => AppColors.error,
    _          => AppColors.warning,
  };

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.divider)),
    child: Row(children: [
      Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
        child: const Center(child: Text('🛍️', style: TextStyle(fontSize: 22)))),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(product.title, style: AppText.semi(13),
          maxLines: 1, overflow: TextOverflow.ellipsis),
        Text('₹${product.price.toStringAsFixed(0)} · ${product.category}',
          style: AppText.body(12)),
      ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _statusColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20)),
        child: Text(
          product.status[0].toUpperCase() + product.status.substring(1),
          style: AppText.semi(11, color: _statusColor)),
      ),
    ]),
  );
}
