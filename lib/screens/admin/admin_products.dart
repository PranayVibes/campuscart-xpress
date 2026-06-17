// lib/screens/admin/admin_products.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});
  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _state = AppState();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _tabs.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  String get _filter => ['all', 'pending', 'approved'][_tabs.index];

  Future<void> _updateStatus(String productId, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .update({'status': status});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Product $status'),
          backgroundColor:
              status == 'approved' ? AppColors.success : AppColors.warning,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed: $e'),
          backgroundColor: AppColors.error,
        ));
      }
    }
  }

  Future<void> _delete(String productId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Product'),
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete',
                style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Product deleted'),
          backgroundColor: AppColors.success,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed: $e'),
          backgroundColor: AppColors.error,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Tab bar (inside Column, not inside PreferredSize) ──
        Material(
          color: Colors.white,
          child: TabBar(
            controller: _tabs,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSub,
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Pending'),
              Tab(text: 'Approved'),
            ],
          ),
        ),

        // ── Product list ──────────────────────────────────────
        Expanded(
          child: StreamBuilder<List<ProductModel>>(
            stream: _state.allProductsStream,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting &&
                  snap.data == null) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary));
              }

              final all = snap.data ?? [];
              final filtered = _filter == 'all'
                  ? all
                  : all.where((p) => p.status == _filter).toList();

              if (filtered.isEmpty) {
                return EmptyState(
                  emoji: '📦',
                  title: 'No ${_filter == 'all' ? '' : _filter} products',
                  subtitle: _filter == 'pending'
                      ? 'No products waiting for approval'
                      : '');
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _ProductTile(
                  product: filtered[i],
                  onApprove: () => _updateStatus(filtered[i].id, 'approved'),
                  onReject:  () => _updateStatus(filtered[i].id, 'rejected'),
                  onDelete:  () => _delete(filtered[i].id),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Product tile widget ────────────────────────────────────────
class _ProductTile extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onApprove, onReject, onDelete;

  const _ProductTile({
    required this.product,
    required this.onApprove,
    required this.onReject,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = product;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info row
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 70,
                    height: 70,
                    child: productImageWidget(p.imageUrl, height: 70),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title,
                          style: AppText.semi(14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(
                        '₹${p.price.toStringAsFixed(0)} · ${p.category} · ${p.condition}',
                        style: AppText.body(12)),
                      const SizedBox(height: 2),
                      Text('Seller: ${p.sellerName}', style: AppText.body(12)),
                      const SizedBox(height: 6),
                      statusBadge(p.status),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Action bar
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(children: [
              if (p.status != 'approved')
                Expanded(
                  child: _ActionBtn(
                    label: 'Approve',
                    color: AppColors.success,
                    icon: Icons.check_circle_outline,
                    onTap: onApprove,
                  ),
                ),
              if (p.status != 'approved' && p.status != 'rejected')
                const SizedBox(width: 8),
              if (p.status != 'rejected')
                Expanded(
                  child: _ActionBtn(
                    label: 'Reject',
                    color: AppColors.warning,
                    icon: Icons.cancel_outlined,
                    onTap: onReject,
                  ),
                ),
              const SizedBox(width: 8),
              _ActionBtn(
                label: 'Delete',
                color: AppColors.error,
                icon: Icons.delete_outline,
                onTap: onDelete,
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(label, style: AppText.semi(12, color: color)),
      ]),
    ),
  );
}
