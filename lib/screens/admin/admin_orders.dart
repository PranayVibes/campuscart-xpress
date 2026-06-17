// lib/screens/admin/admin_orders.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  Color _statusColor(String s) => switch (s.toLowerCase()) {
    'delivered'  => AppColors.success,
    'cancelled'  => AppColors.error,
    'processing' => AppColors.warning,
    _            => AppColors.primary,
  };

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<OrderModel>>(
      stream: AppState().allOrdersStream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting &&
            snap.data == null) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary));
        }

        final orders = snap.data ?? [];

        if (orders.isEmpty) {
          return const EmptyState(
            emoji: '🛒',
            title: 'No Orders Yet',
            subtitle: 'Orders will appear here once users start purchasing');
        }

        final totalRevenue =
            orders.fold<double>(0, (s, o) => s + o.amount);

        return Column(
          children: [
            // Summary strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: AppColors.primaryLight,
              child: Row(children: [
                _strip('Total Orders', '${orders.length}', '📦'),
                const Spacer(),
                _strip('Total Revenue',
                    '₹${totalRevenue.toStringAsFixed(0)}', '💰'),
              ]),
            ),

            // Orders list
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final o = orders[i];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.receipt_long,
                                color: AppColors.primary, size: 20)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(o.orderId, style: AppText.semi(13)),
                                Text(o.productName,
                                    style: AppText.body(12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _statusColor(o.status).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20)),
                            child: Text(o.status,
                                style: AppText.semi(11,
                                    color: _statusColor(o.status)))),
                        ]),
                        const Divider(height: 14),
                        Row(children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Buyer', style: AppText.body(10)),
                              Text(o.buyerName, style: AppText.semi(12)),
                            ],
                          ),
                          const SizedBox(width: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Seller', style: AppText.body(10)),
                              Text(o.sellerName, style: AppText.semi(12)),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('₹${o.amount.toStringAsFixed(2)}',
                                  style: AppText.semi(15,
                                      color: AppColors.primary)),
                              Text(DateFormat('dd MMM yy').format(o.date),
                                  style: AppText.body(10)),
                            ],
                          ),
                        ]),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _strip(String label, String value, String emoji) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 6),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppText.body(10)),
          Text(value,
              style: AppText.semi(14, color: AppColors.primary)),
        ]),
      ]);
}
