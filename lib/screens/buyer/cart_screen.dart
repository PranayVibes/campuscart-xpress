// lib/screens/buyer/cart_screen.dart
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _state = AppState();
  bool _checkingOut = false;

  Future<void> _checkout() async {
    final user = _state.currentUser;
    if (user == null || _state.cart.isEmpty) return;
    setState(() => _checkingOut = true);

    try {
      final db = FirebaseFirestore.instance;
      final rng = Random();

      // Random delivery in 5–6 days
      final deliveryDays = 5 + rng.nextInt(2); // 5 or 6
      final estimatedDelivery = DateTime.now().add(Duration(days: deliveryDays));

      for (final item in _state.cart) {
        final p = item.product;
        final orderId = 'ORD-${const Uuid().v4().substring(0, 8).toUpperCase()}';
        await db.collection('orders').add({
          'orderId':           orderId,
          'productId':         p.id,
          'productName':       p.title,
          'productImage':      p.imageUrl,
          'amount':            p.price * item.quantity,
          'status':            'Pending',
          'buyerId':           user.id,
          'buyerName':         user.name,
          'sellerId':          p.sellerId,
          'sellerName':        p.sellerName,
          'createdAt':         DateTime.now().toIso8601String(),
          'estimatedDelivery': estimatedDelivery.toIso8601String(),
        });
      }

      _state.clearCart();
      if (!mounted) return;

      final deliveryDateStr = DateFormat('dd MMM yyyy').format(estimatedDelivery);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🎉', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 14),
            Text('Order Placed!', style: AppText.heading(22)),
            const SizedBox(height: 10),
            Text('Your items are on their way.',
              style: AppText.body(14), textAlign: TextAlign.center),
            const SizedBox(height: 16),

            // Delivery info card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.local_shipping_outlined,
                    color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text('Estimated Delivery',
                    style: AppText.semi(13, color: AppColors.primary)),
                ]),
                const SizedBox(height: 6),
                Text('$deliveryDays–${deliveryDays + 1} days',
                  style: AppText.heading(18, color: AppColors.primary)),
                Text('By $deliveryDateStr',
                  style: AppText.body(12, color: AppColors.primaryMid)),
              ]),
            ),
            const SizedBox(height: 14),

            // Status tracker preview
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Order Status', style: AppText.semi(12)),
                const SizedBox(height: 8),
                const OrderStatusTracker(status: 'Pending'),
              ]),
            ),
            const SizedBox(height: 8),
          ]),
          actions: [
            TextButton(
              onPressed: () { Navigator.pop(context); Navigator.pop(context); },
              child: Text('View Orders', style: AppText.semi(14, color: AppColors.primary))),
          ],
        ),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Checkout failed: $e'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _checkingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (ctx, _) {
        final cart = _state.cart;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            flexibleSpace: Container(
              decoration: const BoxDecoration(gradient: AppColors.gradHeader)),
            title: Text('My Cart (${cart.length})'),
            actions: [
              if (cart.isNotEmpty)
                TextButton(
                  onPressed: () { _state.clearCart(); },
                  child: Text('Clear', style: AppText.semi(13, color: Colors.white70))),
            ],
          ),
          body: cart.isEmpty
              ? const EmptyState(emoji: '🛒', title: 'Cart is Empty',
                  subtitle: 'Add products to your cart to checkout')
              : Column(children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: cart.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final item = cart[i];
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.divider),
                            boxShadow: [BoxShadow(
                              color: AppColors.primary.withOpacity(0.05),
                              blurRadius: 8, offset: const Offset(0, 2))],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: productImageWidget(item.product.imageUrl, height: 70)),
                              const SizedBox(width: 12),
                              Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.title, style: AppText.semi(13),
                                    maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 2),
                                  Text('₹${item.product.price.toStringAsFixed(0)} each',
                                    style: AppText.body(12)),
                                  Text('Total: ₹${item.total.toStringAsFixed(0)}',
                                    style: AppText.semi(13, color: AppColors.primary)),
                                ],
                              )),
                              Column(children: [
                                Row(children: [
                                  _QtyBtn(Icons.remove, () =>
                                    _state.updateQuantity(item.product.id, item.quantity - 1)),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    child: Text('${item.quantity}', style: AppText.semi(15))),
                                  _QtyBtn(Icons.add, () =>
                                    _state.updateQuantity(item.product.id, item.quantity + 1)),
                                ]),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () => _state.removeFromCart(item.product.id),
                                  child: Text('Remove',
                                    style: AppText.semi(11, color: AppColors.error))),
                              ]),
                            ]),
                          ),
                        );
                      },
                    ),
                  ),

                  // ── Checkout Bar ───────────────────────────
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [BoxShadow(
                        color: Colors.black.withOpacity(0.07),
                        blurRadius: 12, offset: const Offset(0, -4))]),
                    child: Column(children: [
                      // Delivery info banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(children: [
                          const Icon(Icons.local_shipping_outlined,
                            color: AppColors.primary, size: 18),
                          const SizedBox(width: 8),
                          Text('Estimated delivery in 5–6 days after order',
                            style: AppText.label(12, color: AppColors.primary)),
                        ]),
                      ),
                      Row(children: [
                        Text('Total:', style: AppText.semi(16)),
                        const Spacer(),
                        Text('₹${_state.cartTotal.toStringAsFixed(2)}',
                          style: AppText.heading(22, color: AppColors.primary)),
                      ]),
                      const SizedBox(height: 14),
                      GradientButton(
                        label: 'Place Order (${cart.length} item${cart.length != 1 ? "s" : ""})',
                        icon: Icons.check_circle_outline,
                        onPressed: _checkout,
                        loading: _checkingOut,
                      ),
                    ]),
                  ),
                ]),
        );
      },
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 16, color: AppColors.primary)),
  );
}
