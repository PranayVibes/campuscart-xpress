// lib/screens/buyer/stats_screen.dart
import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final user  = state.currentUser;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradHeader)),
        title: const Text('My Stats'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.gradHeader,
              borderRadius: BorderRadius.circular(20)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('📊', style: TextStyle(fontSize: 32)),
              const SizedBox(height: 8),
              Text('Your Activity', style: AppText.heading(20, color: Colors.white)),
              Text('Track your marketplace performance',
                style: AppText.body(13, color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 20),

          // Purchases Stats
          Text('Purchase Stats', style: AppText.semi(16)),
          const SizedBox(height: 12),
          StreamBuilder<List<OrderModel>>(
            stream: state.myPurchasesStream(user.id),
            builder: (ctx, snap) {
              final orders    = snap.data ?? [];
              final total     = orders.fold<double>(0, (s, o) => s + o.amount);
              final delivered = orders.where((o) =>
                o.status.toLowerCase() == 'delivered').length;
              return GridView.count(
                shrinkWrap: true, crossAxisCount: 2,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.3,
                children: [
                  StatCard(title: 'Total Orders', value: '${orders.length}',
                    emoji: '📦', color: AppColors.primary),
                  StatCard(title: 'Total Spent', value: '₹${total.toStringAsFixed(0)}',
                    emoji: '💸', color: AppColors.primaryMid),
                  StatCard(title: 'Delivered', value: '$delivered',
                    emoji: '✅', color: AppColors.success),
                  StatCard(title: 'In Transit', value: '${orders.length - delivered}',
                    emoji: '⏳', color: AppColors.warning),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          Text('Selling Stats', style: AppText.semi(16)),
          const SizedBox(height: 12),
          StreamBuilder<List<ProductModel>>(
            stream: state.myListingsStream(user.id),
            builder: (ctx, snap) {
              final products = snap.data ?? [];
              final approved = products.where((p) => p.status == 'approved').length;
              final pending  = products.where((p) => p.status == 'pending').length;
              final rejected = products.where((p) => p.status == 'rejected').length;
              return GridView.count(
                shrinkWrap: true, crossAxisCount: 2,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.3,
                children: [
                  StatCard(title: 'Total Listings', value: '${products.length}',
                    emoji: '🏪', color: AppColors.primary),
                  StatCard(title: 'Approved', value: '$approved',
                    emoji: '✅', color: AppColors.success),
                  StatCard(title: 'Pending', value: '$pending',
                    emoji: '⏳', color: AppColors.warning),
                  StatCard(title: 'Rejected', value: '$rejected',
                    emoji: '❌', color: AppColors.error),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          Text('Recent Purchases', style: AppText.semi(16)),
          const SizedBox(height: 12),
          StreamBuilder<List<OrderModel>>(
            stream: state.myPurchasesStream(user.id),
            builder: (ctx, snap) {
              final orders = (snap.data ?? []).take(5).toList();
              if (orders.isEmpty) return const EmptyState(
                emoji: '📭', title: 'No Orders', subtitle: 'Start shopping!');
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final o = orders[i];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.divider)),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.shopping_bag,
                          color: AppColors.primary, size: 18)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(o.productName, style: AppText.semi(13),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(o.orderId, style: AppText.body(11)),
                      ])),
                      Text('₹${o.amount.toStringAsFixed(0)}',
                        style: AppText.semi(14, color: AppColors.primary)),
                    ]),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
