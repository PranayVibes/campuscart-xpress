// lib/screens/buyer/orders_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _state = AppState();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final user = _state.currentUser;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradHeader)),
        title: const Text('My Orders'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'Purchases', icon: Icon(Icons.shopping_bag_outlined, size: 18)),
            Tab(text: 'Sales', icon: Icon(Icons.sell_outlined, size: 18)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _OrdersList(
            stream: _state.myPurchasesStream(user.id),
            emptyLabel: 'purchases'),
          _OrdersList(
            stream: _state.mySalesStream(user.id),
            emptyLabel: 'sales',
            isSale: true),
        ],
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  final Stream<List<OrderModel>> stream;
  final String emptyLabel;
  final bool isSale;
  const _OrdersList({required this.stream, required this.emptyLabel, this.isSale = false});

  Color _statusColor(String s) => switch (s.toLowerCase()) {
    'delivered'  => AppColors.success,
    'shipped'    => AppColors.primary,
    'cancelled'  => AppColors.error,
    _            => AppColors.warning, // pending
  };

  IconData _statusIcon(String s) => switch (s.toLowerCase()) {
    'delivered'  => Icons.check_circle,
    'shipped'    => Icons.local_shipping,
    'cancelled'  => Icons.cancel,
    _            => Icons.hourglass_empty,
  };

  @override
  Widget build(BuildContext context) => StreamBuilder<List<OrderModel>>(
    stream: stream,
    builder: (context, snap) {
      if (snap.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator(color: AppColors.primary));
      }
      final orders = snap.data ?? [];
      if (orders.isEmpty) {
        return EmptyState(
          emoji: isSale ? '💰' : '📦',
          title: 'No ${emptyLabel[0].toUpperCase()}${emptyLabel.substring(1)} Yet',
          subtitle: isSale
              ? 'List a product to start selling!'
              : 'Browse products and make your first purchase!');
      }
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, i) {
          final o = orders[i];
          final color = _statusColor(o.status);
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider),
              boxShadow: [BoxShadow(
                color: AppColors.primary.withOpacity(0.05),
                blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Header row
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12)),
                    child: Icon(_statusIcon(o.status), color: color, size: 22)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(o.productName, style: AppText.semi(14), maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                    Text(o.orderId, style: AppText.body(11)),
                  ])),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20)),
                    child: Text(o.status,
                      style: AppText.semi(11, color: color)),
                  ),
                ]),

                const Divider(height: 20),

                // Amount / seller / date row
                Row(children: [
                  _info('Amount', '₹${o.amount.toStringAsFixed(2)}', AppColors.primary),
                  const SizedBox(width: 20),
                  _info(isSale ? 'Buyer' : 'Seller',
                    isSale ? o.buyerName : o.sellerName, AppColors.textPrimary),
                  const Spacer(),
                  _info('Ordered', DateFormat('dd MMM yy').format(o.date), AppColors.textSub),
                ]),

                // Delivery date if available
                if (!isSale && o.estimatedDelivery != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(children: [
                      const Icon(Icons.local_shipping_outlined,
                        color: AppColors.primary, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Est. Delivery: ${DateFormat('dd MMM yyyy').format(o.estimatedDelivery!)}',
                        style: AppText.semi(12, color: AppColors.primary)),
                    ]),
                  ),
                ],

                // Status tracker (only for purchases)
                if (!isSale) ...[
                  const SizedBox(height: 12),
                  OrderStatusTracker(status: o.status),
                ],
              ]),
            ),
          );
        },
      );
    },
  );

  Widget _info(String label, String value, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppText.body(10)),
      Text(value, style: AppText.semi(13, color: color)),
    ],
  );
}
